;; RentScore - Blockchain Rent Payment Credit Scoring System
;; A decentralized platform for building verified renter credit profiles

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-score (err u105))
(define-constant err-not-registered (err u106))
(define-constant err-invalid-property (err u107))
(define-constant err-payment-exists (err u108))
(define-constant err-invalid-date (err u109))
(define-constant err-invalid-status (err u110))

;; Score calculation constants
(define-constant base-score u600)
(define-constant max-score u850)
(define-constant min-score u300)
(define-constant on-time-bonus u5)
(define-constant late-penalty u15)
(define-constant missed-penalty u50)

;; Data Variables
(define-data-var renter-count uint u0)
(define-data-var landlord-count uint u0)
(define-data-var property-count uint u0)
(define-data-var payment-count uint u0)
(define-data-var report-count uint u0)

;; Data Maps

;; Renter profiles with comprehensive rental history
(define-map renters
  principal
  {
    registered-at: uint,
    full-name: (string-ascii 100),
    email: (string-ascii 100),
    total-payments: uint,
    on-time-payments: uint,
    late-payments: uint,
    missed-payments: uint,
    current-score: uint,
    total-rent-paid: uint,
    active-leases: uint,
    profile-active: bool
  }
)

;; Landlord/Property Manager accounts
(define-map landlords
  principal
  {
    registered-at: uint,
    name: (string-ascii 100),
    email: (string-ascii 100),
    properties-managed: uint,
    total-tenants: uint,
    verified: bool,
    active: bool
  }
)

;; Property listings with rental details
(define-map properties
  uint
  {
    property-id: uint,
    landlord: principal,
    address: (string-ascii 200),
    monthly-rent: uint,
    lease-start: uint,
    lease-end: uint,
    current-tenant: (optional principal),
    property-active: bool,
    created-at: uint
  }
)

;; Individual payment records
(define-map payments
  uint
  {
    payment-id: uint,
    renter: principal,
    landlord: principal,
    property-id: uint,
    amount: uint,
    due-date: uint,
    paid-date: uint,
    payment-status: (string-ascii 20),
    days-late: uint,
    recorded-at: uint
  }
)

;; Payment reports and disputes
(define-map reports
  uint
  {
    report-id: uint,
    filed-by: principal,
    renter: principal,
    property-id: uint,
    report-type: (string-ascii 50),
    description: (string-ascii 500),
    severity: uint,
    filed-at: uint,
    resolved: bool
  }
)

;; Renter payment history index
(define-map renter-payment-ids
  { renter: principal, index: uint }
  uint
)

;; Property payment history index
(define-map property-payment-ids
  { property-id: uint, index: uint }
  uint
)

;; Landlord property index
(define-map landlord-property-ids
  { landlord: principal, index: uint }
  uint
)

;; Read-only functions

;; Get renter profile information
(define-read-only (get-renter-profile (renter principal))
  (ok (map-get? renters renter))
)

;; Get landlord information
(define-read-only (get-landlord-info (landlord principal))
  (ok (map-get? landlords landlord))
)

;; Get property details
(define-read-only (get-property-details (property-id uint))
  (ok (map-get? properties property-id))
)

;; Get payment record
(define-read-only (get-payment-record (payment-id uint))
  (ok (map-get? payments payment-id))
)

;; Get report details
(define-read-only (get-report-details (report-id uint))
  (ok (map-get? reports report-id))
)

;; Get renter's current credit score
(define-read-only (get-renter-score (renter principal))
  (match (map-get? renters renter)
    profile (ok (get current-score profile))
    err-not-found
  )
)

;; Check if renter is registered
(define-read-only (is-renter-registered (renter principal))
  (is-some (map-get? renters renter))
)

;; Check if landlord is registered
(define-read-only (is-landlord-registered (landlord principal))
  (is-some (map-get? landlords landlord))
)

;; Get total counts
(define-read-only (get-platform-stats)
  (ok {
    total-renters: (var-get renter-count),
    total-landlords: (var-get landlord-count),
    total-properties: (var-get property-count),
    total-payments: (var-get payment-count),
    total-reports: (var-get report-count)
  })
)

;; Get renter payment history count
(define-read-only (get-renter-payment-count (renter principal))
  (match (map-get? renters renter)
    profile (ok (get total-payments profile))
    err-not-found
  )
)

;; Get specific payment from renter's history
(define-read-only (get-renter-payment-by-index (renter principal) (index uint))
  (match (map-get? renter-payment-ids { renter: renter, index: index })
    payment-id (get-payment-record payment-id)
    (ok none)
  )
)

;; Calculate credit score based on payment history
(define-read-only (calculate-score (total-payments uint) (on-time uint) (late uint) (missed uint))
  (let
    (
      (score-from-on-time (* on-time on-time-bonus))
      (score-from-late (* late late-penalty))
      (score-from-missed (* missed missed-penalty))
      (calculated-score (+ base-score (- score-from-on-time (+ score-from-late score-from-missed))))
    )
    (if (> calculated-score max-score)
      (ok max-score)
      (if (< calculated-score min-score)
        (ok min-score)
        (ok calculated-score)
      )
    )
  )
)

;; Public functions

;; Register a new renter profile
(define-public (register-renter (full-name (string-ascii 100)) (email (string-ascii 100)))
  (let
    ((caller tx-sender))
    (asserts! (is-none (map-get? renters caller)) err-already-exists)
    (map-set renters caller {
      registered-at: burn-block-height,
      full-name: full-name,
      email: email,
      total-payments: u0,
      on-time-payments: u0,
      late-payments: u0,
      missed-payments: u0,
      current-score: base-score,
      total-rent-paid: u0,
      active-leases: u0,
      profile-active: true
    })
    (var-set renter-count (+ (var-get renter-count) u1))
    (ok true)
  )
)

;; Register a new landlord/property manager
(define-public (register-landlord (name (string-ascii 100)) (email (string-ascii 100)))
  (let
    ((caller tx-sender))
    (asserts! (is-none (map-get? landlords caller)) err-already-exists)
    (map-set landlords caller {
      registered-at: burn-block-height,
      name: name,
      email: email,
      properties-managed: u0,
      total-tenants: u0,
      verified: false,
      active: true
    })
    (var-set landlord-count (+ (var-get landlord-count) u1))
    (ok true)
  )
)

;; Register a new property
(define-public (register-property 
    (address (string-ascii 200)) 
    (monthly-rent uint) 
    (lease-start uint) 
    (lease-end uint))
  (let
    (
      (caller tx-sender)
      (new-property-id (+ (var-get property-count) u1))
      (landlord-data (unwrap! (map-get? landlords caller) err-not-registered))
    )
    (asserts! (> monthly-rent u0) err-invalid-amount)
    (asserts! (< lease-start lease-end) err-invalid-date)
    (map-set properties new-property-id {
      property-id: new-property-id,
      landlord: caller,
      address: address,
      monthly-rent: monthly-rent,
      lease-start: lease-start,
      lease-end: lease-end,
      current-tenant: none,
      property-active: true,
      created-at: burn-block-height
    })
    (map-set landlord-property-ids 
      { landlord: caller, index: (get properties-managed landlord-data) }
      new-property-id
    )
    (map-set landlords caller
      (merge landlord-data { properties-managed: (+ (get properties-managed landlord-data) u1) })
    )
    (var-set property-count new-property-id)
    (ok new-property-id)
  )
)

;; Assign tenant to property
(define-public (assign-tenant (property-id uint) (tenant principal))
  (let
    (
      (caller tx-sender)
      (property-data (unwrap! (map-get? properties property-id) err-not-found))
      (renter-data (unwrap! (map-get? renters tenant) err-not-registered))
    )
    (asserts! (is-eq caller (get landlord property-data)) err-unauthorized)
    (asserts! (is-none (get current-tenant property-data)) err-already-exists)
    (map-set properties property-id
      (merge property-data { current-tenant: (some tenant) })
    )
    (map-set renters tenant
      (merge renter-data { active-leases: (+ (get active-leases renter-data) u1) })
    )
    (ok true)
  )
)

;; Record a rent payment
(define-public (record-payment 
    (renter principal)
    (property-id uint)
    (amount uint)
    (due-date uint)
    (paid-date uint))
  (let
    (
      (caller tx-sender)
      (property-data (unwrap! (map-get? properties property-id) err-invalid-property))
      (renter-data (unwrap! (map-get? renters renter) err-not-registered))
      (new-payment-id (+ (var-get payment-count) u1))
      (days-late (if (> paid-date due-date) (- paid-date due-date) u0))
      (status (if (is-eq paid-date due-date) 
                "on-time" 
                (if (<= days-late u5) "late" "very-late")))
    )
    (asserts! (is-eq caller (get landlord property-data)) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Record the payment
    (map-set payments new-payment-id {
      payment-id: new-payment-id,
      renter: renter,
      landlord: caller,
      property-id: property-id,
      amount: amount,
      due-date: due-date,
      paid-date: paid-date,
      payment-status: status,
      days-late: days-late,
      recorded-at: burn-block-height
    })
    
    ;; Index payment for renter
    (map-set renter-payment-ids
      { renter: renter, index: (get total-payments renter-data) }
      new-payment-id
    )
    
    ;; Update renter statistics
    (let
      (
        (new-total-payments (+ (get total-payments renter-data) u1))
        (new-on-time (if (is-eq status "on-time") 
                       (+ (get on-time-payments renter-data) u1) 
                       (get on-time-payments renter-data)))
        (new-late (if (not (is-eq status "on-time")) 
                    (+ (get late-payments renter-data) u1) 
                    (get late-payments renter-data)))
        (new-total-rent (+ (get total-rent-paid renter-data) amount))
        (new-score (unwrap-panic (calculate-score 
                     new-total-payments 
                     new-on-time 
                     new-late 
                     (get missed-payments renter-data))))
      )
      (map-set renters renter {
        registered-at: (get registered-at renter-data),
        full-name: (get full-name renter-data),
        email: (get email renter-data),
        total-payments: new-total-payments,
        on-time-payments: new-on-time,
        late-payments: new-late,
        missed-payments: (get missed-payments renter-data),
        current-score: new-score,
        total-rent-paid: new-total-rent,
        active-leases: (get active-leases renter-data),
        profile-active: (get profile-active renter-data)
      })
    )
    
    (var-set payment-count new-payment-id)
    (ok new-payment-id)
  )
)

;; Report a missed payment
(define-public (report-missed-payment (renter principal) (property-id uint) (due-date uint))
  (let
    (
      (caller tx-sender)
      (property-data (unwrap! (map-get? properties property-id) err-invalid-property))
      (renter-data (unwrap! (map-get? renters renter) err-not-registered))
      (new-payment-id (+ (var-get payment-count) u1))
    )
    (asserts! (is-eq caller (get landlord property-data)) err-unauthorized)
    
    ;; Record missed payment
    (map-set payments new-payment-id {
      payment-id: new-payment-id,
      renter: renter,
      landlord: caller,
      property-id: property-id,
      amount: (get monthly-rent property-data),
      due-date: due-date,
      paid-date: u0,
      payment-status: "missed",
      days-late: u0,
      recorded-at: burn-block-height
    })
    
    ;; Update renter statistics
    (let
      (
        (new-total-payments (+ (get total-payments renter-data) u1))
        (new-missed (+ (get missed-payments renter-data) u1))
        (new-score (unwrap-panic (calculate-score 
                     new-total-payments 
                     (get on-time-payments renter-data)
                     (get late-payments renter-data)
                     new-missed)))
      )
      (map-set renters renter
        (merge renter-data {
          total-payments: new-total-payments,
          missed-payments: new-missed,
          current-score: new-score
        })
      )
    )
    
    (var-set payment-count new-payment-id)
    (ok new-payment-id)
  )
)

;; File a report or dispute
(define-public (file-report 
    (renter principal)
    (property-id uint)
    (report-type (string-ascii 50))
    (description (string-ascii 500))
    (severity uint))
  (let
    (
      (caller tx-sender)
      (new-report-id (+ (var-get report-count) u1))
    )
    (asserts! (or (is-landlord-registered caller) (is-eq caller renter)) err-unauthorized)
    (asserts! (<= severity u10) err-invalid-score)
    
    (map-set reports new-report-id {
      report-id: new-report-id,
      filed-by: caller,
      renter: renter,
      property-id: property-id,
      report-type: report-type,
      description: description,
      severity: severity,
      filed-at: burn-block-height,
      resolved: false
    })
    
    (var-set report-count new-report-id)
    (ok new-report-id)
  )
)

;; Resolve a report
(define-public (resolve-report (report-id uint))
  (let
    (
      (caller tx-sender)
      (report-data (unwrap! (map-get? reports report-id) err-not-found))
    )
    (asserts! (is-eq caller contract-owner) err-owner-only)
    (map-set reports report-id
      (merge report-data { resolved: true })
    )
    (ok true)
  )
)

;; Update renter profile information
(define-public (update-renter-profile (full-name (string-ascii 100)) (email (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (renter-data (unwrap! (map-get? renters caller) err-not-registered))
    )
    (map-set renters caller
      (merge renter-data {
        full-name: full-name,
        email: email
      })
    )
    (ok true)
  )
)

;; Deactivate renter profile
(define-public (deactivate-renter-profile)
  (let
    (
      (caller tx-sender)
      (renter-data (unwrap! (map-get? renters caller) err-not-registered))
    )
    (map-set renters caller
      (merge renter-data { profile-active: false })
    )
    (ok true)
  )
)

;; Reactivate renter profile
(define-public (reactivate-renter-profile)
  (let
    (
      (caller tx-sender)
      (renter-data (unwrap! (map-get? renters caller) err-not-registered))
    )
    (map-set renters caller
      (merge renter-data { profile-active: true })
    )
    (ok true)
  )
)

;; Verify landlord (owner only)
(define-public (verify-landlord (landlord principal))
  (let
    (
      (landlord-data (unwrap! (map-get? landlords landlord) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set landlords landlord
      (merge landlord-data { verified: true })
    )
    (ok true)
  )
)

;; Remove tenant from property
(define-public (remove-tenant (property-id uint))
  (let
    (
      (caller tx-sender)
      (property-data (unwrap! (map-get? properties property-id) err-not-found))
      (tenant (unwrap! (get current-tenant property-data) err-not-found))
      (renter-data (unwrap! (map-get? renters tenant) err-not-registered))
    )
    (asserts! (is-eq caller (get landlord property-data)) err-unauthorized)
    (map-set properties property-id
      (merge property-data { current-tenant: none })
    )
    (map-set renters tenant
      (merge renter-data { 
        active-leases: (if (> (get active-leases renter-data) u0)
                        (- (get active-leases renter-data) u1)
                        u0)
      })
    )
    (ok true)
  )
)

;; title: rent-score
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

