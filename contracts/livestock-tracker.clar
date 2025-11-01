;; Livestock Tracker Smart Contract
;; Tracks animal identity, health treatments, movements, and slaughter compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-animal (err u103))
(define-constant err-already-slaughtered (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var animal-id-nonce uint u0)
(define-data-var health-record-nonce uint u0)
(define-data-var movement-record-nonce uint u0)

;; Data Maps

;; Animal registry
(define-map animals
  { animal-id: uint }
  {
    breed: (string-ascii 50),
    birth-date: uint,
    origin: (string-ascii 100),
    current-owner: principal,
    current-location: (string-ascii 100),
    is-slaughtered: bool,
    registered-at: uint,
    registered-by: principal
  }
)

;; Health records
(define-map health-records
  { record-id: uint }
  {
    animal-id: uint,
    treatment-type: (string-ascii 50),
    medication: (string-ascii 100),
    veterinarian: principal,
    treatment-date: uint,
    notes: (string-ascii 200),
    recorded-at: uint
  }
)

;; Movement records
(define-map movement-records
  { movement-id: uint }
  {
    animal-id: uint,
    from-location: (string-ascii 100),
    to-location: (string-ascii 100),
    from-owner: principal,
    to-owner: principal,
    transport-conditions: (string-ascii 100),
    movement-date: uint,
    recorded-at: uint
  }
)

;; Slaughter records
(define-map slaughter-records
  { animal-id: uint }
  {
    facility: (string-ascii 100),
    slaughter-date: uint,
    compliance-verified: bool,
    inspector: principal,
    product-codes: (string-ascii 200),
    recorded-at: uint
  }
)

;; Animal to health records mapping
(define-map animal-health-records
  { animal-id: uint, record-index: uint }
  { record-id: uint }
)

;; Animal to movement records mapping
(define-map animal-movement-records
  { animal-id: uint, movement-index: uint }
  { movement-id: uint }
)

;; Count maps
(define-map animal-health-count
  { animal-id: uint }
  { count: uint }
)

(define-map animal-movement-count
  { animal-id: uint }
  { count: uint }
)

;; Public Functions

;; Register a new animal
(define-public (register-animal (breed (string-ascii 50)) (birth-date uint) (origin (string-ascii 100)) (location (string-ascii 100)))
  (let
    (
      (new-id (+ (var-get animal-id-nonce) u1))
    )
    (asserts! (> (len breed) u0) err-invalid-animal)
    (asserts! (> (len origin) u0) err-invalid-animal)
    (map-set animals
      { animal-id: new-id }
      {
        breed: breed,
        birth-date: birth-date,
        origin: origin,
        current-owner: tx-sender,
        current-location: location,
        is-slaughtered: false,
        registered-at: block-height,
        registered-by: tx-sender
      }
    )
    (var-set animal-id-nonce new-id)
    (ok new-id)
  )
)

;; Record a health event
(define-public (record-health-event 
    (animal-id uint) 
    (treatment-type (string-ascii 50)) 
    (medication (string-ascii 100)) 
    (treatment-date uint)
    (notes (string-ascii 200)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (new-record-id (+ (var-get health-record-nonce) u1))
      (current-count (default-to u0 (get count (map-get? animal-health-count { animal-id: animal-id }))))
    )
    (asserts! (not (get is-slaughtered animal)) err-already-slaughtered)
    (asserts! (> (len treatment-type) u0) err-invalid-animal)
    
    ;; Create health record
    (map-set health-records
      { record-id: new-record-id }
      {
        animal-id: animal-id,
        treatment-type: treatment-type,
        medication: medication,
        veterinarian: tx-sender,
        treatment-date: treatment-date,
        notes: notes,
        recorded-at: block-height
      }
    )
    
    ;; Link record to animal
    (map-set animal-health-records
      { animal-id: animal-id, record-index: current-count }
      { record-id: new-record-id }
    )
    
    ;; Update count
    (map-set animal-health-count
      { animal-id: animal-id }
      { count: (+ current-count u1) }
    )
    
    (var-set health-record-nonce new-record-id)
    (ok new-record-id)
  )
)

;; Record animal movement
(define-public (record-movement
    (animal-id uint)
    (to-location (string-ascii 100))
    (to-owner principal)
    (transport-conditions (string-ascii 100))
    (movement-date uint))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (new-movement-id (+ (var-get movement-record-nonce) u1))
      (current-count (default-to u0 (get count (map-get? animal-movement-count { animal-id: animal-id }))))
    )
    (asserts! (is-eq tx-sender (get current-owner animal)) err-unauthorized)
    (asserts! (not (get is-slaughtered animal)) err-already-slaughtered)
    (asserts! (> (len to-location) u0) err-invalid-animal)
    
    ;; Create movement record
    (map-set movement-records
      { movement-id: new-movement-id }
      {
        animal-id: animal-id,
        from-location: (get current-location animal),
        to-location: to-location,
        from-owner: (get current-owner animal),
        to-owner: to-owner,
        transport-conditions: transport-conditions,
        movement-date: movement-date,
        recorded-at: block-height
      }
    )
    
    ;; Link movement to animal
    (map-set animal-movement-records
      { animal-id: animal-id, movement-index: current-count }
      { movement-id: new-movement-id }
    )
    
    ;; Update count
    (map-set animal-movement-count
      { animal-id: animal-id }
      { count: (+ current-count u1) }
    )
    
    ;; Update animal location and owner
    (map-set animals
      { animal-id: animal-id }
      (merge animal {
        current-owner: to-owner,
        current-location: to-location
      })
    )
    
    (var-set movement-record-nonce new-movement-id)
    (ok new-movement-id)
  )
)

;; Record slaughter
(define-public (record-slaughter
    (animal-id uint)
    (facility (string-ascii 100))
    (slaughter-date uint)
    (compliance-verified bool)
    (product-codes (string-ascii 200)))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get current-owner animal)) err-unauthorized)
    (asserts! (not (get is-slaughtered animal)) err-already-slaughtered)
    (asserts! (> (len facility) u0) err-invalid-animal)
    
    ;; Create slaughter record
    (map-set slaughter-records
      { animal-id: animal-id }
      {
        facility: facility,
        slaughter-date: slaughter-date,
        compliance-verified: compliance-verified,
        inspector: tx-sender,
        product-codes: product-codes,
        recorded-at: block-height
      }
    )
    
    ;; Update animal status
    (map-set animals
      { animal-id: animal-id }
      (merge animal { is-slaughtered: true })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get animal information
(define-read-only (get-animal-info (animal-id uint))
  (map-get? animals { animal-id: animal-id })
)

;; Get health record
(define-read-only (get-health-record (record-id uint))
  (map-get? health-records { record-id: record-id })
)

;; Get movement record
(define-read-only (get-movement-record (movement-id uint))
  (map-get? movement-records { movement-id: movement-id })
)

;; Get slaughter record
(define-read-only (get-slaughter-record (animal-id uint))
  (map-get? slaughter-records { animal-id: animal-id })
)

;; Get animal health record count
(define-read-only (get-animal-health-count (animal-id uint))
  (default-to u0 (get count (map-get? animal-health-count { animal-id: animal-id })))
)

;; Get animal movement count
(define-read-only (get-animal-movement-count (animal-id uint))
  (default-to u0 (get count (map-get? animal-movement-count { animal-id: animal-id })))
)

;; Get specific health record for an animal by index
(define-read-only (get-animal-health-record-by-index (animal-id uint) (index uint))
  (match (map-get? animal-health-records { animal-id: animal-id, record-index: index })
    record-ref (map-get? health-records { record-id: (get record-id record-ref) })
    none
  )
)

;; Get specific movement record for an animal by index
(define-read-only (get-animal-movement-record-by-index (animal-id uint) (index uint))
  (match (map-get? animal-movement-records { animal-id: animal-id, movement-index: index })
    movement-ref (map-get? movement-records { movement-id: (get movement-id movement-ref) })
    none
  )
)

;; Verify compliance status
(define-read-only (verify-compliance (animal-id uint))
  (let
    (
      (animal (unwrap! (map-get? animals { animal-id: animal-id }) err-not-found))
      (slaughter-record (map-get? slaughter-records { animal-id: animal-id }))
    )
    (if (get is-slaughtered animal)
      (ok (get compliance-verified (unwrap! slaughter-record err-not-found)))
      (ok true)
    )
  )
)

;; Get current animal nonce
(define-read-only (get-animal-nonce)
  (var-get animal-id-nonce)
)


;; title: livestock-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

