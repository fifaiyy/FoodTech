;; title: FoodTech - AgTech Supply Chain & Innovation Platform
;; version: 1.0.0
;; summary: Smart contract for managing vertical farms, cellular agriculture, precision farming, and food supply chain
;; description: A comprehensive AgTech platform that tracks farm operations, certifications, and supply chain transparency

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-params (err u105))

;; Farm types
(define-constant FARM-TYPE-VERTICAL u1)
(define-constant FARM-TYPE-CELLULAR u2)
(define-constant FARM-TYPE-PRECISION u3)
(define-constant FARM-TYPE-TRADITIONAL u4)

;; Product status
(define-constant STATUS-PLANTED u1)
(define-constant STATUS-GROWING u2)
(define-constant STATUS-HARVESTED u3)
(define-constant STATUS-PROCESSED u4)
(define-constant STATUS-DISTRIBUTED u5)

;; data vars
(define-data-var farm-id-nonce uint u0)
(define-data-var product-id-nonce uint u0)
(define-data-var certification-id-nonce uint u0)

;; data maps

;; Farm registry
(define-map farms
    { farm-id: uint }
    {
        owner: principal,
        name: (string-ascii 100),
        farm-type: uint,
        location: (string-ascii 100),
        size-sqm: uint,
        registered-at: uint,
        active: bool,
        certifications: (list 10 uint)
    }
)

;; Product tracking
(define-map products
    { product-id: uint }
    {
        farm-id: uint,
        name: (string-ascii 50),
        quantity: uint,
        unit: (string-ascii 20),
        planted-date: uint,
        harvest-date: (optional uint),
        status: uint,
        temperature: (optional int),
        humidity: (optional uint),
        nutrients: (optional (string-ascii 100)),
        verified: bool
    }
)

;; Certifications (Organic, Non-GMO, etc.)
(define-map certifications
    { cert-id: uint }
    {
        farm-id: uint,
        cert-type: (string-ascii 50),
        issuer: principal,
        issued-date: uint,
        expiry-date: uint,
        active: bool
    }
)

;; Supply chain events
(define-map supply-chain-events
    { product-id: uint, event-index: uint }
    {
        event-type: (string-ascii 50),
        timestamp: uint,
        location: (string-ascii 100),
        handler: principal,
        notes: (string-ascii 200)
    }
)

;; Track event count per product
(define-map product-event-count
    { product-id: uint }
    { count: uint }
)

;; Farm ownership verification
(define-map farm-operators
    { farm-id: uint, operator: principal }
    { authorized: bool }
)

;; public functions

;; Register a new farm
(define-public (register-farm (name (string-ascii 100)) (farm-type uint) (location (string-ascii 100)) (size-sqm uint))
    (let
        (
            (new-farm-id (+ (var-get farm-id-nonce) u1))
        )
        (asserts! (or
            (is-eq farm-type FARM-TYPE-VERTICAL)
            (is-eq farm-type FARM-TYPE-CELLULAR)
            (is-eq farm-type FARM-TYPE-PRECISION)
            (is-eq farm-type FARM-TYPE-TRADITIONAL)
        ) err-invalid-params)
        (asserts! (> size-sqm u0) err-invalid-params)

        (map-set farms
            { farm-id: new-farm-id }
            {
                owner: tx-sender,
                name: name,
                farm-type: farm-type,
                location: location,
                size-sqm: size-sqm,
                registered-at: block-height,
                active: true,
                certifications: (list)
            }
        )
        (map-set farm-operators
            { farm-id: new-farm-id, operator: tx-sender }
            { authorized: true }
        )
        (var-set farm-id-nonce new-farm-id)
        (ok new-farm-id)
    )
)

;; Add operator to farm
(define-public (add-farm-operator (farm-id uint) (operator principal))
    (let
        (
            (farm (unwrap! (map-get? farms { farm-id: farm-id }) err-not-found))
        )
        (asserts! (is-eq (get owner farm) tx-sender) err-owner-only)
        (map-set farm-operators
            { farm-id: farm-id, operator: operator }
            { authorized: true }
        )
        (ok true)
    )
)

;; Register a new product/batch
(define-public (register-product
    (farm-id uint)
    (name (string-ascii 50))
    (quantity uint)
    (unit (string-ascii 20))
    (temperature (optional int))
    (humidity (optional uint))
    (nutrients (optional (string-ascii 100)))
)
    (let
        (
            (new-product-id (+ (var-get product-id-nonce) u1))
            (farm (unwrap! (map-get? farms { farm-id: farm-id }) err-not-found))
        )
        (asserts! (is-authorized-operator farm-id tx-sender) err-unauthorized)
        (asserts! (get active farm) err-invalid-status)
        (asserts! (> quantity u0) err-invalid-params)

        (map-set products
            { product-id: new-product-id }
            {
                farm-id: farm-id,
                name: name,
                quantity: quantity,
                unit: unit,
                planted-date: block-height,
                harvest-date: none,
                status: STATUS-PLANTED,
                temperature: temperature,
                humidity: humidity,
                nutrients: nutrients,
                verified: false
            }
        )
        (map-set product-event-count
            { product-id: new-product-id }
            { count: u0 }
        )
        (var-set product-id-nonce new-product-id)
        (ok new-product-id)
    )
)

;; Update product status
(define-public (update-product-status (product-id uint) (new-status uint))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (farm-id (get farm-id product))
        )
        (asserts! (is-authorized-operator farm-id tx-sender) err-unauthorized)
        (asserts! (or
            (is-eq new-status STATUS-PLANTED)
            (is-eq new-status STATUS-GROWING)
            (is-eq new-status STATUS-HARVESTED)
            (is-eq new-status STATUS-PROCESSED)
            (is-eq new-status STATUS-DISTRIBUTED)
        ) err-invalid-status)

        (map-set products
            { product-id: product-id }
            (merge product {
                status: new-status,
                harvest-date: (if (is-eq new-status STATUS-HARVESTED)
                    (some block-height)
                    (get harvest-date product)
                )
            })
        )
        (ok true)
    )
)

;; Add supply chain event
(define-public (add-supply-chain-event
    (product-id uint)
    (event-type (string-ascii 50))
    (location (string-ascii 100))
    (notes (string-ascii 200))
)
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (event-count-data (unwrap! (map-get? product-event-count { product-id: product-id }) err-not-found))
            (current-count (get count event-count-data))
            (new-count (+ current-count u1))
        )
        (map-set supply-chain-events
            { product-id: product-id, event-index: new-count }
            {
                event-type: event-type,
                timestamp: block-height,
                location: location,
                handler: tx-sender,
                notes: notes
            }
        )
        (map-set product-event-count
            { product-id: product-id }
            { count: new-count }
        )
        (ok new-count)
    )
)

;; Issue certification
(define-public (issue-certification
    (farm-id uint)
    (cert-type (string-ascii 50))
    (expiry-date uint)
)
    (let
        (
            (new-cert-id (+ (var-get certification-id-nonce) u1))
            (farm (unwrap! (map-get? farms { farm-id: farm-id }) err-not-found))
        )
        (asserts! (> expiry-date block-height) err-invalid-params)

        (map-set certifications
            { cert-id: new-cert-id }
            {
                farm-id: farm-id,
                cert-type: cert-type,
                issuer: tx-sender,
                issued-date: block-height,
                expiry-date: expiry-date,
                active: true
            }
        )
        (var-set certification-id-nonce new-cert-id)
        (ok new-cert-id)
    )
)

;; Verify product (quality control)
(define-public (verify-product (product-id uint))
    (let
        (
            (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
            (farm-id (get farm-id product))
        )
        (asserts! (is-authorized-operator farm-id tx-sender) err-unauthorized)

        (map-set products
            { product-id: product-id }
            (merge product { verified: true })
        )
        (ok true)
    )
)

;; Update farm status
(define-public (update-farm-status (farm-id uint) (active bool))
    (let
        (
            (farm (unwrap! (map-get? farms { farm-id: farm-id }) err-not-found))
        )
        (asserts! (is-eq (get owner farm) tx-sender) err-owner-only)

        (map-set farms
            { farm-id: farm-id }
            (merge farm { active: active })
        )
        (ok true)
    )
)

;; read only functions

;; Get farm details
(define-read-only (get-farm (farm-id uint))
    (ok (map-get? farms { farm-id: farm-id }))
)

;; Get product details
(define-read-only (get-product (product-id uint))
    (ok (map-get? products { product-id: product-id }))
)

;; Get certification details
(define-read-only (get-certification (cert-id uint))
    (ok (map-get? certifications { cert-id: cert-id }))
)

;; Get supply chain event
(define-read-only (get-supply-chain-event (product-id uint) (event-index uint))
    (ok (map-get? supply-chain-events { product-id: product-id, event-index: event-index }))
)

;; Get product event count
(define-read-only (get-product-event-count (product-id uint))
    (ok (map-get? product-event-count { product-id: product-id }))
)

;; Check if operator is authorized
(define-read-only (is-farm-operator (farm-id uint) (operator principal))
    (default-to false (get authorized (map-get? farm-operators { farm-id: farm-id, operator: operator })))
)

;; Get current nonces
(define-read-only (get-farm-count)
    (ok (var-get farm-id-nonce))
)

(define-read-only (get-product-count)
    (ok (var-get product-id-nonce))
)

(define-read-only (get-certification-count)
    (ok (var-get certification-id-nonce))
)

;; private functions

;; Check if caller is authorized operator for farm
(define-private (is-authorized-operator (farm-id uint) (operator principal))
    (let
        (
            (farm (unwrap! (map-get? farms { farm-id: farm-id }) false))
        )
        (or
            (is-eq (get owner farm) operator)
            (is-farm-operator farm-id operator)
        )
    )
)
