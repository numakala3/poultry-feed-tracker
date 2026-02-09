;; Poultry Feed Distribution Tracking System
;; A comprehensive solution for transparent feed and supplement delivery management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-quantity (err u105))
(define-constant err-expired-batch (err u106))
(define-constant err-invalid-quality (err u107))
(define-constant err-payment-failed (err u108))
(define-constant err-delivery-not-pending (err u109))
(define-constant err-not-registered (err u110))
(define-constant err-already-delivered (err u111))
(define-constant err-invalid-amount (err u112))
(define-constant err-batch-unavailable (err u113))

;; Delivery status codes
(define-constant status-pending u1)
(define-constant status-assigned u2)
(define-constant status-in-transit u3)
(define-constant status-delivered u4)
(define-constant status-disputed u5)
(define-constant status-cancelled u6)

;; Data Variables
(define-data-var next-batch-id uint u1)
(define-data-var next-delivery-id uint u1)
(define-data-var total-suppliers uint u0)
(define-data-var total-farms uint u0)
(define-data-var total-deliveries uint u0)
(define-data-var system-active bool true)

;; Data Maps

;; Supplier registration and profiles
(define-map suppliers
  principal
  {
    name: (string-ascii 100),
    description: (string-ascii 200),
    registered-at: uint,
    active: bool,
    total-batches: uint,
    total-deliveries: uint,
    reputation-score: uint
  }
)

;; Farm registration and profiles
(define-map farms
  principal
  {
    name: (string-ascii 100),
    location: (string-ascii 150),
    registered-at: uint,
    active: bool,
    total-orders: uint,
    reputation-score: uint
  }
)

;; Feed batch records
(define-map feed-batches
  uint
  {
    batch-id: uint,
    supplier: principal,
    feed-type: (string-ascii 100),
    total-quantity: uint,
    available-quantity: uint,
    quality-score: uint,
    certification: (string-ascii 150),
    production-date: uint,
    expiration-date: uint,
    is-expired: bool,
    created-at: uint
  }
)

;; Delivery orders
(define-map delivery-orders
  uint
  {
    order-id: uint,
    batch-id: uint,
    supplier: principal,
    farm: principal,
    quantity: uint,
    payment-amount: uint,
    status: uint,
    created-at: uint,
    assigned-at: uint,
    transit-at: uint,
    delivered-at: uint,
    payment-released: bool
  }
)

;; Payment escrow tracking
(define-map delivery-payments
  uint
  {
    delivery-id: uint,
    amount: uint,
    deposited-by: principal,
    deposited-at: uint,
    released: bool,
    released-at: uint
  }
)

;; Quality inspection records
(define-map quality-inspections
  { batch-id: uint, inspection-number: uint }
  {
    inspector: principal,
    quality-score: uint,
    notes: (string-ascii 200),
    passed: bool,
    inspected-at: uint
  }
)

;; Delivery disputes
(define-map delivery-disputes
  uint
  {
    delivery-id: uint,
    raised-by: principal,
    reason: (string-ascii 300),
    raised-at: uint,
    resolved: bool,
    resolution: (string-ascii 300)
  }
)

;; Tracking inspection counts per batch
(define-map batch-inspection-count
  uint
  uint
)

;; Read-only functions

(define-read-only (get-supplier-info (supplier principal))
  (map-get? suppliers supplier)
)

(define-read-only (get-farm-info (farm principal))
  (map-get? farms farm)
)

(define-read-only (get-batch-details (batch-id uint))
  (map-get? feed-batches batch-id)
)

(define-read-only (get-delivery-details (delivery-id uint))
  (map-get? delivery-orders delivery-id)
)

(define-read-only (get-payment-details (delivery-id uint))
  (map-get? delivery-payments delivery-id)
)

(define-read-only (get-dispute-details (delivery-id uint))
  (map-get? delivery-disputes delivery-id)
)

(define-read-only (is-supplier-registered (supplier principal))
  (is-some (map-get? suppliers supplier))
)

(define-read-only (is-farm-registered (farm principal))
  (is-some (map-get? farms farm))
)

(define-read-only (get-system-stats)
  {
    total-suppliers: (var-get total-suppliers),
    total-farms: (var-get total-farms),
    total-deliveries: (var-get total-deliveries),
    next-batch-id: (var-get next-batch-id),
    next-delivery-id: (var-get next-delivery-id),
    system-active: (var-get system-active)
  }
)

(define-read-only (get-quality-inspection (batch-id uint) (inspection-number uint))
  (map-get? quality-inspections { batch-id: batch-id, inspection-number: inspection-number })
)

;; Private functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (check-supplier-active (supplier principal))
  (match (map-get? suppliers supplier)
    supplier-data (get active supplier-data)
    false
  )
)

(define-private (check-farm-active (farm principal))
  (match (map-get? farms farm)
    farm-data (get active farm-data)
    false
  )
)

(define-private (is-batch-expired (batch-id uint))
  (match (map-get? feed-batches batch-id)
    batch-data (get is-expired batch-data)
    true
  )
)

;; Public functions

;; Administrative functions

(define-public (toggle-system-status)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set system-active (not (var-get system-active)))
    (ok (var-get system-active))
  )
)

;; Supplier registration
(define-public (register-supplier (name (string-ascii 100)) (description (string-ascii 200)))
  (let
    (
      (supplier tx-sender)
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-none (map-get? suppliers supplier)) err-already-exists)
    (map-set suppliers supplier {
      name: name,
      description: description,
      registered-at: stacks-block-height,
      active: true,
      total-batches: u0,
      total-deliveries: u0,
      reputation-score: u100
    })
    (var-set total-suppliers (+ (var-get total-suppliers) u1))
    (ok supplier)
  )
)

;; Farm registration
(define-public (register-farm (name (string-ascii 100)) (location (string-ascii 150)))
  (let
    (
      (farm tx-sender)
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-none (map-get? farms farm)) err-already-exists)
    (map-set farms farm {
      name: name,
      location: location,
      registered-at: stacks-block-height,
      active: true,
      total-orders: u0,
      reputation-score: u100
    })
    (var-set total-farms (+ (var-get total-farms) u1))
    (ok farm)
  )
)

;; Update supplier status
(define-public (update-supplier-status (supplier principal) (active bool))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-some (map-get? suppliers supplier)) err-not-found)
    (map-set suppliers supplier
      (merge (unwrap-panic (map-get? suppliers supplier)) { active: active })
    )
    (ok true)
  )
)

;; Update farm status
(define-public (update-farm-status (farm principal) (active bool))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-some (map-get? farms farm)) err-not-found)
    (map-set farms farm
      (merge (unwrap-panic (map-get? farms farm)) { active: active })
    )
    (ok true)
  )
)

;; Create feed batch
(define-public (create-feed-batch
  (feed-type (string-ascii 100))
  (quantity uint)
  (quality-score uint)
  (certification (string-ascii 150))
  (expiration-blocks uint)
)
  (let
    (
      (batch-id (var-get next-batch-id))
      (supplier tx-sender)
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (check-supplier-active supplier) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-amount)
    (asserts! (and (>= quality-score u0) (<= quality-score u100)) err-invalid-quality)
    
    (map-set feed-batches batch-id {
      batch-id: batch-id,
      supplier: supplier,
      feed-type: feed-type,
      total-quantity: quantity,
      available-quantity: quantity,
      quality-score: quality-score,
      certification: certification,
      production-date: stacks-block-height,
      expiration-date: (+ stacks-block-height expiration-blocks),
      is-expired: false,
      created-at: stacks-block-height
    })
    
    (map-set suppliers supplier
      (merge (unwrap-panic (map-get? suppliers supplier)) 
        { total-batches: (+ (get total-batches (unwrap-panic (map-get? suppliers supplier))) u1) }
      )
    )
    
    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

;; Update batch quality after inspection
(define-public (update-batch-quality
  (batch-id uint)
  (new-quality-score uint)
  (notes (string-ascii 200))
  (passed bool)
)
  (let
    (
      (batch (unwrap! (map-get? feed-batches batch-id) err-not-found))
      (inspection-num (default-to u0 (map-get? batch-inspection-count batch-id)))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (and (>= new-quality-score u0) (<= new-quality-score u100)) err-invalid-quality)
    
    (map-set quality-inspections
      { batch-id: batch-id, inspection-number: (+ inspection-num u1) }
      {
        inspector: tx-sender,
        quality-score: new-quality-score,
        notes: notes,
        passed: passed,
        inspected-at: stacks-block-height
      }
    )
    
    (map-set batch-inspection-count batch-id (+ inspection-num u1))
    
    (map-set feed-batches batch-id
      (merge batch { quality-score: new-quality-score })
    )
    
    (ok true)
  )
)

;; Mark batch as expired
(define-public (mark-batch-expired (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? feed-batches batch-id) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (or (is-eq tx-sender (get supplier batch)) (is-contract-owner)) err-unauthorized)
    
    (map-set feed-batches batch-id
      (merge batch { is-expired: true })
    )
    (ok true)
  )
)

;; Create delivery order
(define-public (create-delivery-order
  (batch-id uint)
  (farm principal)
  (quantity uint)
  (payment-amount uint)
)
  (let
    (
      (delivery-id (var-get next-delivery-id))
      (batch (unwrap! (map-get? feed-batches batch-id) err-not-found))
      (supplier (get supplier batch))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (check-farm-active farm) err-not-registered)
    (asserts! (is-eq tx-sender farm) err-unauthorized)
    (asserts! (not (is-batch-expired batch-id)) err-expired-batch)
    (asserts! (<= quantity (get available-quantity batch)) err-insufficient-quantity)
    (asserts! (> payment-amount u0) err-invalid-amount)
    
    (map-set delivery-orders delivery-id {
      order-id: delivery-id,
      batch-id: batch-id,
      supplier: supplier,
      farm: farm,
      quantity: quantity,
      payment-amount: payment-amount,
      status: status-pending,
      created-at: stacks-block-height,
      assigned-at: u0,
      transit-at: u0,
      delivered-at: u0,
      payment-released: false
    })
    
    (map-set feed-batches batch-id
      (merge batch { available-quantity: (- (get available-quantity batch) quantity) })
    )
    
    (map-set farms farm
      (merge (unwrap-panic (map-get? farms farm))
        { total-orders: (+ (get total-orders (unwrap-panic (map-get? farms farm))) u1) }
      )
    )
    
    (var-set next-delivery-id (+ delivery-id u1))
    (var-set total-deliveries (+ (var-get total-deliveries) u1))
    (ok delivery-id)
  )
)

;; Assign delivery (mark as assigned by supplier)
(define-public (assign-delivery (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-eq tx-sender (get supplier delivery)) err-unauthorized)
    (asserts! (is-eq (get status delivery) status-pending) err-invalid-status)
    
    (map-set delivery-orders delivery-id
      (merge delivery {
        status: status-assigned,
        assigned-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Update delivery to in-transit
(define-public (mark-in-transit (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-eq tx-sender (get supplier delivery)) err-unauthorized)
    (asserts! (is-eq (get status delivery) status-assigned) err-invalid-status)
    
    (map-set delivery-orders delivery-id
      (merge delivery {
        status: status-in-transit,
        transit-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Confirm delivery
(define-public (confirm-delivery (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
      (supplier (get supplier delivery))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-eq tx-sender (get farm delivery)) err-unauthorized)
    (asserts! (is-eq (get status delivery) status-in-transit) err-invalid-status)
    
    (map-set delivery-orders delivery-id
      (merge delivery {
        status: status-delivered,
        delivered-at: stacks-block-height
      })
    )
    
    (map-set suppliers supplier
      (merge (unwrap-panic (map-get? suppliers supplier))
        { total-deliveries: (+ (get total-deliveries (unwrap-panic (map-get? suppliers supplier))) u1) }
      )
    )
    
    (ok true)
  )
)

;; Deposit payment to escrow
(define-public (deposit-payment (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
      (amount (get payment-amount delivery))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-eq tx-sender (get farm delivery)) err-unauthorized)
    (asserts! (is-none (map-get? delivery-payments delivery-id)) err-already-exists)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set delivery-payments delivery-id {
      delivery-id: delivery-id,
      amount: amount,
      deposited-by: tx-sender,
      deposited-at: stacks-block-height,
      released: false,
      released-at: u0
    })
    
    (ok true)
  )
)

;; Release payment after delivery
(define-public (release-payment (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
      (payment (unwrap! (map-get? delivery-payments delivery-id) err-not-found))
      (amount (get amount payment))
      (supplier (get supplier delivery))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (or (is-eq tx-sender (get farm delivery)) (is-contract-owner)) err-unauthorized)
    (asserts! (is-eq (get status delivery) status-delivered) err-delivery-not-pending)
    (asserts! (not (get released payment)) err-already-delivered)
    
    (try! (as-contract (stx-transfer? amount tx-sender supplier)))
    
    (map-set delivery-payments delivery-id
      (merge payment {
        released: true,
        released-at: stacks-block-height
      })
    )
    
    (map-set delivery-orders delivery-id
      (merge delivery { payment-released: true })
    )
    
    (ok true)
  )
)

;; Raise dispute
(define-public (raise-dispute (delivery-id uint) (reason (string-ascii 300)))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (or (is-eq tx-sender (get farm delivery)) (is-eq tx-sender (get supplier delivery))) err-unauthorized)
    (asserts! (is-none (map-get? delivery-disputes delivery-id)) err-already-exists)
    
    (map-set delivery-disputes delivery-id {
      delivery-id: delivery-id,
      raised-by: tx-sender,
      reason: reason,
      raised-at: stacks-block-height,
      resolved: false,
      resolution: ""
    })
    
    (map-set delivery-orders delivery-id
      (merge delivery { status: status-disputed })
    )
    
    (ok true)
  )
)

;; Resolve dispute
(define-public (resolve-dispute (delivery-id uint) (resolution (string-ascii 300)) (new-status uint))
  (let
    (
      (dispute (unwrap! (map-get? delivery-disputes delivery-id) err-not-found))
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (get resolved dispute)) err-already-delivered)
    
    (map-set delivery-disputes delivery-id
      (merge dispute {
        resolved: true,
        resolution: resolution
      })
    )
    
    (map-set delivery-orders delivery-id
      (merge delivery { status: new-status })
    )
    
    (ok true)
  )
)

;; Cancel delivery order
(define-public (cancel-delivery (delivery-id uint))
  (let
    (
      (delivery (unwrap! (map-get? delivery-orders delivery-id) err-not-found))
      (batch (unwrap! (map-get? feed-batches (get batch-id delivery)) err-not-found))
    )
    (asserts! (var-get system-active) err-invalid-status)
    (asserts! (or (is-eq tx-sender (get farm delivery)) (is-contract-owner)) err-unauthorized)
    (asserts! (is-eq (get status delivery) status-pending) err-invalid-status)
    
    (map-set delivery-orders delivery-id
      (merge delivery { status: status-cancelled })
    )
    
    (map-set feed-batches (get batch-id delivery)
      (merge batch { 
        available-quantity: (+ (get available-quantity batch) (get quantity delivery)) 
      })
    )
    
    (ok true)
  )
)

;; Update supplier reputation
(define-public (update-supplier-reputation (supplier principal) (new-score uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-some (map-get? suppliers supplier)) err-not-found)
    (asserts! (<= new-score u100) err-invalid-quality)
    
    (map-set suppliers supplier
      (merge (unwrap-panic (map-get? suppliers supplier)) { reputation-score: new-score })
    )
    (ok true)
  )
)

;; Update farm reputation
(define-public (update-farm-reputation (farm principal) (new-score uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-some (map-get? farms farm)) err-not-found)
    (asserts! (<= new-score u100) err-invalid-quality)
    
    (map-set farms farm
      (merge (unwrap-panic (map-get? farms farm)) { reputation-score: new-score })
    )
    (ok true)
  )
)

;; title: poultry-feed-tracker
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

