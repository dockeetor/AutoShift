;; title: AutoShift
;; version: 1.0.0
;; summary: Autonomous mobility protocol tracking self-driving tech adoption
;; description: Smart contract for tracking vehicle autonomy levels, self-driving technology adoption,
;; and next-gen transportation infrastructure development on the Stacks blockchain.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-autonomy-level (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-input (err u105))

;; Autonomy levels based on SAE J3016 standard
(define-constant LEVEL-0 u0) ;; No Automation
(define-constant LEVEL-1 u1) ;; Driver Assistance
(define-constant LEVEL-2 u2) ;; Partial Automation
(define-constant LEVEL-3 u3) ;; Conditional Automation
(define-constant LEVEL-4 u4) ;; High Automation
(define-constant LEVEL-5 u5) ;; Full Automation

;; data vars
(define-data-var total-vehicles uint u0)
(define-data-var total-infrastructure-sites uint u0)
(define-data-var total-technology-providers uint u0)

;; data maps

;; Vehicle registry with autonomy tracking
(define-map vehicles
  { vehicle-id: (string-ascii 50) }
  {
    owner: principal,
    manufacturer: (string-ascii 100),
    model: (string-ascii 100),
    autonomy-level: uint,
    registration-date: uint,
    last-update: uint,
    miles-driven: uint,
    active: bool
  }
)

;; Technology providers (manufacturers, software companies)
(define-map tech-providers
  { provider-id: principal }
  {
    name: (string-ascii 100),
    provider-type: (string-ascii 50),
    autonomy-level-certified: uint,
    vehicles-deployed: uint,
    registration-date: uint,
    verified: bool
  }
)

;; Infrastructure development tracking
(define-map infrastructure-sites
  { site-id: (string-ascii 50) }
  {
    location: (string-ascii 200),
    infrastructure-type: (string-ascii 100),
    operator: principal,
    autonomy-support-level: uint,
    installation-date: uint,
    status: (string-ascii 20),
    vehicles-served: uint
  }
)

;; Adoption metrics by region
(define-map regional-adoption
  { region: (string-ascii 100) }
  {
    total-vehicles: uint,
    avg-autonomy-level: uint,
    infrastructure-count: uint,
    last-updated: uint
  }
)

;; Vehicle autonomy level history
(define-map autonomy-history
  { vehicle-id: (string-ascii 50), timestamp: uint }
  {
    previous-level: uint,
    new-level: uint,
    updated-by: principal
  }
)

;; Authorization for tech providers and operators
(define-map authorized-entities
  { entity: principal }
  { authorized: bool, role: (string-ascii 50) }
)

;; public functions

;; Register a new autonomous vehicle
(define-public (register-vehicle
    (vehicle-id (string-ascii 50))
    (manufacturer (string-ascii 100))
    (model (string-ascii 100))
    (autonomy-level uint))
  (let
    (
      (caller tx-sender)
    )
    ;; Validate autonomy level
    (asserts! (<= autonomy-level LEVEL-5) err-invalid-autonomy-level)
    ;; Check if vehicle already exists
    (asserts! (is-none (map-get? vehicles { vehicle-id: vehicle-id })) err-already-exists)

    ;; Register vehicle
    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        owner: caller,
        manufacturer: manufacturer,
        model: model,
        autonomy-level: autonomy-level,
        registration-date: stacks-block-height,
        last-update: stacks-block-height,
        miles-driven: u0,
        active: true
      }
    )

    ;; Increment total vehicles
    (var-set total-vehicles (+ (var-get total-vehicles) u1))

    (ok true)
  )
)

;; Update vehicle autonomy level (for upgrades)
(define-public (update-autonomy-level
    (vehicle-id (string-ascii 50))
    (new-level uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Validate new level
    (asserts! (<= new-level LEVEL-5) err-invalid-autonomy-level)
    ;; Check ownership or authorization
    (asserts! (or
      (is-eq caller (get owner vehicle))
      (is-authorized caller)) err-unauthorized)

    ;; Record history
    (map-set autonomy-history
      { vehicle-id: vehicle-id, timestamp: stacks-block-height }
      {
        previous-level: (get autonomy-level vehicle),
        new-level: new-level,
        updated-by: caller
      }
    )

    ;; Update vehicle
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        autonomy-level: new-level,
        last-update: stacks-block-height
      })
    )

    (ok true)
  )
)

;; Update vehicle mileage
(define-public (update-mileage
    (vehicle-id (string-ascii 50))
    (miles uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership or authorization
    (asserts! (or
      (is-eq caller (get owner vehicle))
      (is-authorized caller)) err-unauthorized)

    ;; Update mileage
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        miles-driven: miles,
        last-update: stacks-block-height
      })
    )

    (ok true)
  )
)

;; Register technology provider
(define-public (register-tech-provider
    (name (string-ascii 100))
    (provider-type (string-ascii 50))
    (autonomy-level-certified uint))
  (let
    (
      (caller tx-sender)
    )
    ;; Validate autonomy level
    (asserts! (<= autonomy-level-certified LEVEL-5) err-invalid-autonomy-level)
    ;; Check if already registered
    (asserts! (is-none (map-get? tech-providers { provider-id: caller })) err-already-exists)

    ;; Register provider
    (map-set tech-providers
      { provider-id: caller }
      {
        name: name,
        provider-type: provider-type,
        autonomy-level-certified: autonomy-level-certified,
        vehicles-deployed: u0,
        registration-date: stacks-block-height,
        verified: false
      }
    )

    ;; Increment total
    (var-set total-technology-providers (+ (var-get total-technology-providers) u1))

    (ok true)
  )
)

;; Verify technology provider (owner only)
(define-public (verify-tech-provider (provider-id principal))
  (let
    (
      (provider (unwrap! (map-get? tech-providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set tech-providers
      { provider-id: provider-id }
      (merge provider { verified: true })
    )

    (ok true)
  )
)

;; Register infrastructure site
(define-public (register-infrastructure
    (site-id (string-ascii 50))
    (location (string-ascii 200))
    (infrastructure-type (string-ascii 100))
    (autonomy-support-level uint))
  (let
    (
      (caller tx-sender)
    )
    ;; Validate autonomy level
    (asserts! (<= autonomy-support-level LEVEL-5) err-invalid-autonomy-level)
    ;; Check if site already exists
    (asserts! (is-none (map-get? infrastructure-sites { site-id: site-id })) err-already-exists)

    ;; Register infrastructure
    (map-set infrastructure-sites
      { site-id: site-id }
      {
        location: location,
        infrastructure-type: infrastructure-type,
        operator: caller,
        autonomy-support-level: autonomy-support-level,
        installation-date: stacks-block-height,
        status: "active",
        vehicles-served: u0
      }
    )

    ;; Increment total
    (var-set total-infrastructure-sites (+ (var-get total-infrastructure-sites) u1))

    (ok true)
  )
)

;; Update infrastructure status
(define-public (update-infrastructure-status
    (site-id (string-ascii 50))
    (new-status (string-ascii 20)))
  (let
    (
      (site (unwrap! (map-get? infrastructure-sites { site-id: site-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check if caller is operator or owner
    (asserts! (or
      (is-eq caller (get operator site))
      (is-eq caller contract-owner)) err-unauthorized)

    ;; Update status
    (map-set infrastructure-sites
      { site-id: site-id }
      (merge site { status: new-status })
    )

    (ok true)
  )
)

;; Update regional adoption metrics
(define-public (update-regional-metrics
    (region (string-ascii 100))
    (vehicle-count uint)
    (avg-level uint)
    (infra-count uint))
  (begin
    ;; Only authorized entities or owner can update
    (asserts! (or (is-authorized tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
    (asserts! (<= avg-level LEVEL-5) err-invalid-autonomy-level)

    (map-set regional-adoption
      { region: region }
      {
        total-vehicles: vehicle-count,
        avg-autonomy-level: avg-level,
        infrastructure-count: infra-count,
        last-updated: stacks-block-height
      }
    )

    (ok true)
  )
)

;; Authorize entity (owner only)
(define-public (authorize-entity (entity principal) (role (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set authorized-entities
      { entity: entity }
      { authorized: true, role: role }
    )

    (ok true)
  )
)

;; Revoke authorization (owner only)
(define-public (revoke-authorization (entity principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set authorized-entities
      { entity: entity }
      { authorized: false, role: "" }
    )

    (ok true)
  )
)

;; read only functions

;; Get vehicle details
(define-read-only (get-vehicle (vehicle-id (string-ascii 50)))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

;; Get technology provider details
(define-read-only (get-tech-provider (provider-id principal))
  (map-get? tech-providers { provider-id: provider-id })
)

;; Get infrastructure site details
(define-read-only (get-infrastructure-site (site-id (string-ascii 50)))
  (map-get? infrastructure-sites { site-id: site-id })
)

;; Get regional adoption metrics
(define-read-only (get-regional-adoption (region (string-ascii 100)))
  (map-get? regional-adoption { region: region })
)

;; Get autonomy history entry
(define-read-only (get-autonomy-history (vehicle-id (string-ascii 50)) (timestamp uint))
  (map-get? autonomy-history { vehicle-id: vehicle-id, timestamp: timestamp })
)

;; Get total vehicles registered
(define-read-only (get-total-vehicles)
  (ok (var-get total-vehicles))
)

;; Get total infrastructure sites
(define-read-only (get-total-infrastructure-sites)
  (ok (var-get total-infrastructure-sites))
)

;; Get total technology providers
(define-read-only (get-total-tech-providers)
  (ok (var-get total-technology-providers))
)

;; Check if entity is authorized
(define-read-only (is-authorized (entity principal))
  (match (map-get? authorized-entities { entity: entity })
    auth-data (get authorized auth-data)
    false
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Calculate adoption rate for a specific autonomy level
(define-read-only (calculate-level-adoption-rate (target-level uint))
  (ok target-level) ;; Placeholder - in production would aggregate vehicle data
)
