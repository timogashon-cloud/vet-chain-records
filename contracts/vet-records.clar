;; VetChain Records - Blockchain-Secured Veterinary Medical Records System
;; Manages pet medical histories, vaccinations, and authorized clinic access

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-authorized-clinic (err u105))
(define-constant err-pet-inactive (err u106))
(define-constant err-invalid-date (err u107))

;; Data Variables
(define-data-var pet-id-counter uint u0)
(define-data-var medical-record-id-counter uint u0)
(define-data-var vaccination-id-counter uint u0)

;; Data Maps

;; Pet profile storage
(define-map pets
  { pet-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    species: (string-ascii 30),
    breed: (string-ascii 50),
    date-of-birth: uint,
    microchip-id: (optional (string-ascii 20)),
    color: (string-ascii 30),
    weight-kg: uint,
    is-active: bool,
    registration-date: uint,
    emergency-contact: (optional principal)
  }
)

;; Medical visit records
(define-map medical-records
  { record-id: uint }
  {
    pet-id: uint,
    veterinarian: principal,
    clinic-name: (string-ascii 100),
    visit-date: uint,
    diagnosis: (string-ascii 500),
    treatment: (string-ascii 500),
    prescription: (optional (string-ascii 300)),
    next-visit-date: (optional uint),
    visit-type: (string-ascii 50),
    notes: (string-ascii 500),
    recorded-by: principal,
    record-timestamp: uint
  }
)

;; Vaccination records
(define-map vaccinations
  { vaccination-id: uint }
  {
    pet-id: uint,
    vaccine-name: (string-ascii 100),
    vaccine-type: (string-ascii 50),
    administered-date: uint,
    batch-number: (string-ascii 50),
    administered-by: principal,
    clinic-name: (string-ascii 100),
    next-due-date: uint,
    adverse-reaction: bool,
    reaction-notes: (optional (string-ascii 300)),
    record-timestamp: uint
  }
)

;; Authorized clinics per pet
(define-map authorized-clinics
  { pet-id: uint, clinic: principal }
  {
    authorized: bool,
    authorized-date: uint,
    authorization-type: (string-ascii 30),
    expiry-date: (optional uint)
  }
)

;; Pet medical record count tracker
(define-map pet-medical-count
  { pet-id: uint }
  { count: uint }
)

;; Pet vaccination count tracker
(define-map pet-vaccination-count
  { pet-id: uint }
  { count: uint }
)

;; Allergy and condition tracking
(define-map pet-allergies
  { pet-id: uint, allergy-index: uint }
  {
    allergy-name: (string-ascii 100),
    severity: (string-ascii 20),
    diagnosed-date: uint,
    notes: (string-ascii 200)
  }
)

(define-map pet-chronic-conditions
  { pet-id: uint, condition-index: uint }
  {
    condition-name: (string-ascii 100),
    diagnosed-date: uint,
    treatment-plan: (string-ascii 300),
    status: (string-ascii 20)
  }
)

;; Read-only functions

(define-read-only (get-pet-info (pet-id uint))
  (map-get? pets { pet-id: pet-id })
)

(define-read-only (get-medical-record (record-id uint))
  (map-get? medical-records { record-id: record-id })
)

(define-read-only (get-vaccination-record (vaccination-id uint))
  (map-get? vaccinations { vaccination-id: vaccination-id })
)

(define-read-only (get-pet-medical-count (pet-id uint))
  (default-to { count: u0 } (map-get? pet-medical-count { pet-id: pet-id }))
)

(define-read-only (get-pet-vaccination-count (pet-id uint))
  (default-to { count: u0 } (map-get? pet-vaccination-count { pet-id: pet-id }))
)

(define-read-only (check-authorization (pet-id uint) (clinic principal))
  (match (map-get? authorized-clinics { pet-id: pet-id, clinic: clinic })
    auth-data (get authorized auth-data)
    false
  )
)

(define-read-only (get-pet-allergy (pet-id uint) (allergy-index uint))
  (map-get? pet-allergies { pet-id: pet-id, allergy-index: allergy-index })
)

(define-read-only (get-pet-condition (pet-id uint) (condition-index uint))
  (map-get? pet-chronic-conditions { pet-id: pet-id, condition-index: condition-index })
)

(define-read-only (get-current-pet-id)
  (var-get pet-id-counter)
)

(define-read-only (get-current-medical-record-id)
  (var-get medical-record-id-counter)
)

(define-read-only (get-current-vaccination-id)
  (var-get vaccination-id-counter)
)

;; Private functions

(define-private (is-pet-owner (pet-id uint) (caller principal))
  (match (map-get? pets { pet-id: pet-id })
    pet-data (is-eq (get owner pet-data) caller)
    false
  )
)

(define-private (is-authorized-clinic-or-owner (pet-id uint) (caller principal))
  (or
    (is-pet-owner pet-id caller)
    (check-authorization pet-id caller)
  )
)

(define-private (validate-date (date uint))
  (and (> date u0) (<= date u4102444800))
)

;; Public functions

(define-public (register-pet 
    (name (string-ascii 50))
    (species (string-ascii 30))
    (breed (string-ascii 50))
    (date-of-birth uint)
    (microchip-id (optional (string-ascii 20)))
    (color (string-ascii 30))
    (weight-kg uint)
    (emergency-contact (optional principal))
  )
  (let
    (
      (new-pet-id (+ (var-get pet-id-counter) u1))
      (current-time stacks-block-height)
    )
    (asserts! (validate-date date-of-birth) err-invalid-date)
    (asserts! (> weight-kg u0) err-invalid-input)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len species) u0) err-invalid-input)
    
    (map-set pets
      { pet-id: new-pet-id }
      {
        owner: tx-sender,
        name: name,
        species: species,
        breed: breed,
        date-of-birth: date-of-birth,
        microchip-id: microchip-id,
        color: color,
        weight-kg: weight-kg,
        is-active: true,
        registration-date: current-time,
        emergency-contact: emergency-contact
      }
    )
    
    (var-set pet-id-counter new-pet-id)
    (ok new-pet-id)
  )
)

(define-public (add-medical-record
    (pet-id uint)
    (clinic-name (string-ascii 100))
    (visit-date uint)
    (diagnosis (string-ascii 500))
    (treatment (string-ascii 500))
    (prescription (optional (string-ascii 300)))
    (next-visit-date (optional uint))
    (visit-type (string-ascii 50))
    (notes (string-ascii 500))
  )
  (let
    (
      (new-record-id (+ (var-get medical-record-id-counter) u1))
      (current-time stacks-block-height)
      (current-count (get count (get-pet-medical-count pet-id)))
    )
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    (asserts! (validate-date visit-date) err-invalid-date)
    (asserts! (> (len diagnosis) u0) err-invalid-input)
    
    (map-set medical-records
      { record-id: new-record-id }
      {
        pet-id: pet-id,
        veterinarian: tx-sender,
        clinic-name: clinic-name,
        visit-date: visit-date,
        diagnosis: diagnosis,
        treatment: treatment,
        prescription: prescription,
        next-visit-date: next-visit-date,
        visit-type: visit-type,
        notes: notes,
        recorded-by: tx-sender,
        record-timestamp: current-time
      }
    )
    
    (map-set pet-medical-count
      { pet-id: pet-id }
      { count: (+ current-count u1) }
    )
    
    (var-set medical-record-id-counter new-record-id)
    (ok new-record-id)
  )
)

(define-public (add-vaccination
    (pet-id uint)
    (vaccine-name (string-ascii 100))
    (vaccine-type (string-ascii 50))
    (administered-date uint)
    (batch-number (string-ascii 50))
    (clinic-name (string-ascii 100))
    (next-due-date uint)
    (adverse-reaction bool)
    (reaction-notes (optional (string-ascii 300)))
  )
  (let
    (
      (new-vaccination-id (+ (var-get vaccination-id-counter) u1))
      (current-time stacks-block-height)
      (current-count (get count (get-pet-vaccination-count pet-id)))
    )
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    (asserts! (validate-date administered-date) err-invalid-date)
    (asserts! (validate-date next-due-date) err-invalid-date)
    (asserts! (> (len vaccine-name) u0) err-invalid-input)
    
    (map-set vaccinations
      { vaccination-id: new-vaccination-id }
      {
        pet-id: pet-id,
        vaccine-name: vaccine-name,
        vaccine-type: vaccine-type,
        administered-date: administered-date,
        batch-number: batch-number,
        administered-by: tx-sender,
        clinic-name: clinic-name,
        next-due-date: next-due-date,
        adverse-reaction: adverse-reaction,
        reaction-notes: reaction-notes,
        record-timestamp: current-time
      }
    )
    
    (map-set pet-vaccination-count
      { pet-id: pet-id }
      { count: (+ current-count u1) }
    )
    
    (var-set vaccination-id-counter new-vaccination-id)
    (ok new-vaccination-id)
  )
)

(define-public (authorize-clinic
    (pet-id uint)
    (clinic principal)
    (authorization-type (string-ascii 30))
    (expiry-date (optional uint))
  )
  (let
    (
      (current-time stacks-block-height)
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    
    (map-set authorized-clinics
      { pet-id: pet-id, clinic: clinic }
      {
        authorized: true,
        authorized-date: current-time,
        authorization-type: authorization-type,
        expiry-date: expiry-date
      }
    )
    (ok true)
  )
)

(define-public (revoke-clinic-access
    (pet-id uint)
    (clinic principal)
  )
  (begin
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    
    (map-delete authorized-clinics { pet-id: pet-id, clinic: clinic })
    (ok true)
  )
)

(define-public (update-pet-weight
    (pet-id uint)
    (new-weight-kg uint)
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (> new-weight-kg u0) err-invalid-input)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { weight-kg: new-weight-kg })
    )
    (ok true)
  )
)

(define-public (update-microchip
    (pet-id uint)
    (microchip-id (string-ascii 20))
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    (asserts! (> (len microchip-id) u0) err-invalid-input)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { microchip-id: (some microchip-id) })
    )
    (ok true)
  )
)

(define-public (update-emergency-contact
    (pet-id uint)
    (emergency-contact principal)
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { emergency-contact: (some emergency-contact) })
    )
    (ok true)
  )
)

(define-public (deactivate-pet
    (pet-id uint)
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-pet
    (pet-id uint)
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { is-active: true })
    )
    (ok true)
  )
)

(define-public (transfer-pet-ownership
    (pet-id uint)
    (new-owner principal)
  )
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-not-found))
    )
    (asserts! (is-pet-owner pet-id tx-sender) err-owner-only)
    (asserts! (not (is-eq new-owner tx-sender)) err-invalid-input)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { owner: new-owner })
    )
    (ok true)
  )
)

(define-public (add-pet-allergy
    (pet-id uint)
    (allergy-index uint)
    (allergy-name (string-ascii 100))
    (severity (string-ascii 20))
    (diagnosed-date uint)
    (notes (string-ascii 200))
  )
  (begin
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    (asserts! (validate-date diagnosed-date) err-invalid-date)
    (asserts! (> (len allergy-name) u0) err-invalid-input)
    
    (map-set pet-allergies
      { pet-id: pet-id, allergy-index: allergy-index }
      {
        allergy-name: allergy-name,
        severity: severity,
        diagnosed-date: diagnosed-date,
        notes: notes
      }
    )
    (ok true)
  )
)

(define-public (add-chronic-condition
    (pet-id uint)
    (condition-index uint)
    (condition-name (string-ascii 100))
    (diagnosed-date uint)
    (treatment-plan (string-ascii 300))
    (status (string-ascii 20))
  )
  (begin
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? pets { pet-id: pet-id })) err-not-found)
    (asserts! (validate-date diagnosed-date) err-invalid-date)
    (asserts! (> (len condition-name) u0) err-invalid-input)
    
    (map-set pet-chronic-conditions
      { pet-id: pet-id, condition-index: condition-index }
      {
        condition-name: condition-name,
        diagnosed-date: diagnosed-date,
        treatment-plan: treatment-plan,
        status: status
      }
    )
    (ok true)
  )
)

(define-public (update-condition-status
    (pet-id uint)
    (condition-index uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (condition-data (unwrap! (map-get? pet-chronic-conditions { pet-id: pet-id, condition-index: condition-index }) err-not-found))
    )
    (asserts! (is-authorized-clinic-or-owner pet-id tx-sender) err-unauthorized)
    (asserts! (> (len new-status) u0) err-invalid-input)
    
    (map-set pet-chronic-conditions
      { pet-id: pet-id, condition-index: condition-index }
      (merge condition-data { status: new-status })
    )
    (ok true)
  )
)

;; title: vet-records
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

