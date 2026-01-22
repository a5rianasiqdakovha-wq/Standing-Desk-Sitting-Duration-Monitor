;; title: permanent-sitting-position-lock
;; version: 1.0.0
;; summary: Detects when desk hasn't moved in 6+ months
;; description: This contract monitors standing desk adjustment patterns and identifies 
;; when desks remain in permanent sitting positions for extended periods (6+ months),
;; exposing the ergonomic reality of underutilized height-adjustable workstations.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-not-registered (err u103))
(define-constant err-invalid-timestamp (err u104))
(define-constant err-no-adjustments (err u105))

;; Lock threshold: 6 months in blocks (approximately 4320 blocks per month)
(define-constant lock-threshold u25920)

;; Warning threshold: 3 months in blocks
(define-constant warning-threshold u12960)

;; data vars
;;
(define-data-var total-registered-desks uint u0)
(define-data-var total-locked-desks uint u0)
(define-data-var contract-active bool true)

;; data maps
;;

;; Desk registration and tracking
(define-map desk-registry
  { owner: principal }
  {
    registered-at: uint,
    last-adjustment: uint,
    total-adjustments: uint,
    is-locked: bool,
    lock-detected-at: uint
  }
)

;; Adjustment history tracking
(define-map adjustment-history
  { owner: principal, adjustment-id: uint }
  {
    timestamp: uint,
    block-height: uint
  }
)

;; Lock events tracking
(define-map lock-events
  { owner: principal, event-id: uint }
  {
    locked-at: uint,
    duration-before-lock: uint,
    total-adjustments-before-lock: uint
  }
)

;; Statistics tracking
(define-map desk-statistics
  { owner: principal }
  {
    longest-sitting-period: uint,
    average-adjustment-interval: uint,
    warning-count: uint,
    lock-count: uint
  }
)

;; public functions
;;

;; Register a new desk for monitoring
(define-public (register-desk)
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (is-none (map-get? desk-registry { owner: caller })) err-already-registered)
    
    (map-set desk-registry
      { owner: caller }
      {
        registered-at: current-height,
        last-adjustment: current-height,
        total-adjustments: u0,
        is-locked: false,
        lock-detected-at: u0
      }
    )
    
    (map-set desk-statistics
      { owner: caller }
      {
        longest-sitting-period: u0,
        average-adjustment-interval: u0,
        warning-count: u0,
        lock-count: u0
      }
    )
    
    (var-set total-registered-desks (+ (var-get total-registered-desks) u1))
    (ok true)
  )
)

;; Record a desk adjustment
(define-public (record-adjustment)
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
      (desk-info (unwrap! (map-get? desk-registry { owner: caller }) err-not-registered))
      (stats (unwrap! (map-get? desk-statistics { owner: caller }) err-not-registered))
      (adjustment-count (get total-adjustments desk-info))
      (sitting-duration (- current-height (get last-adjustment desk-info)))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    
    ;; Update longest sitting period if applicable
    (if (> sitting-duration (get longest-sitting-period stats))
      (map-set desk-statistics
        { owner: caller }
        (merge stats { longest-sitting-period: sitting-duration })
      )
      true
    )
    
    ;; Check if desk was locked and unlock it
    (if (get is-locked desk-info)
      (begin
        (var-set total-locked-desks (- (var-get total-locked-desks) u1))
        true
      )
      true
    )
    
    ;; Record the adjustment
    (map-set adjustment-history
      { owner: caller, adjustment-id: adjustment-count }
      {
        timestamp: current-height,
        block-height: current-height
      }
    )
    
    ;; Update desk registry
    (map-set desk-registry
      { owner: caller }
      (merge desk-info {
        last-adjustment: current-height,
        total-adjustments: (+ adjustment-count u1),
        is-locked: false,
        lock-detected-at: u0
      })
    )
    
    ;; Calculate and update average adjustment interval
    (if (> adjustment-count u0)
      (let
        (
          (total-duration (- current-height (get registered-at desk-info)))
          (avg-interval (/ total-duration (+ adjustment-count u1)))
        )
        (map-set desk-statistics
          { owner: caller }
          (merge stats { average-adjustment-interval: avg-interval })
        )
      )
      true
    )
    
    (ok true)
  )
)

;; Check and update lock status
(define-public (check-lock-status (desk-owner principal))
  (let
    (
      (current-height stacks-block-height)
      (desk-info (unwrap! (map-get? desk-registry { owner: desk-owner }) err-not-registered))
      (sitting-duration (- current-height (get last-adjustment desk-info)))
      (stats (unwrap! (map-get? desk-statistics { owner: desk-owner }) err-not-registered))
      (lock-count (get lock-count stats))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    
    ;; Check for warning threshold
    (if (and (>= sitting-duration warning-threshold) (< sitting-duration lock-threshold))
      (map-set desk-statistics
        { owner: desk-owner }
        (merge stats { warning-count: (+ (get warning-count stats) u1) })
      )
      true
    )
    
    ;; Check for lock threshold
    (if (and (>= sitting-duration lock-threshold) (not (get is-locked desk-info)))
      (begin
        ;; Mark desk as locked
        (map-set desk-registry
          { owner: desk-owner }
          (merge desk-info {
            is-locked: true,
            lock-detected-at: current-height
          })
        )
        
        ;; Record lock event
        (map-set lock-events
          { owner: desk-owner, event-id: lock-count }
          {
            locked-at: current-height,
            duration-before-lock: sitting-duration,
            total-adjustments-before-lock: (get total-adjustments desk-info)
          }
        )
        
        ;; Update statistics
        (map-set desk-statistics
          { owner: desk-owner }
          (merge stats { lock-count: (+ lock-count u1) })
        )
        
        ;; Update total locked desks
        (var-set total-locked-desks (+ (var-get total-locked-desks) u1))
        (ok true)
      )
      (ok false)
    )
  )
)

;; Admin function to toggle contract active status
(define-public (toggle-contract-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; read only functions
;;

;; Get desk information
(define-read-only (get-desk-info (desk-owner principal))
  (map-get? desk-registry { owner: desk-owner })
)

;; Get current sitting duration
(define-read-only (get-sitting-duration (desk-owner principal))
  (match (map-get? desk-registry { owner: desk-owner })
    desk-info (ok (- stacks-block-height (get last-adjustment desk-info)))
    err-not-registered
  )
)

;; Check if desk is locked
(define-read-only (is-desk-locked (desk-owner principal))
  (match (map-get? desk-registry { owner: desk-owner })
    desk-info (ok (get is-locked desk-info))
    err-not-registered
  )
)

;; Get desk statistics
(define-read-only (get-desk-statistics (desk-owner principal))
  (map-get? desk-statistics { owner: desk-owner })
)

;; Get adjustment history
(define-read-only (get-adjustment-record (desk-owner principal) (adjustment-id uint))
  (map-get? adjustment-history { owner: desk-owner, adjustment-id: adjustment-id })
)

;; Get lock event
(define-read-only (get-lock-event (desk-owner principal) (event-id uint))
  (map-get? lock-events { owner: desk-owner, event-id: event-id })
)

;; Get total registered desks
(define-read-only (get-total-registered-desks)
  (ok (var-get total-registered-desks))
)

;; Get total locked desks
(define-read-only (get-total-locked-desks)
  (ok (var-get total-locked-desks))
)

;; Check if desk needs warning
(define-read-only (needs-warning (desk-owner principal))
  (match (map-get? desk-registry { owner: desk-owner })
    desk-info
      (let
        (
          (sitting-duration (- stacks-block-height (get last-adjustment desk-info)))
        )
        (ok (>= sitting-duration warning-threshold))
      )
    err-not-registered
  )
)

;; Get contract status
(define-read-only (get-contract-status)
  (ok (var-get contract-active))
)

;; Calculate lock risk percentage (0-100)
(define-read-only (get-lock-risk (desk-owner principal))
  (match (map-get? desk-registry { owner: desk-owner })
    desk-info
      (let
        (
          (sitting-duration (- stacks-block-height (get last-adjustment desk-info)))
          (risk-percentage (/ (* sitting-duration u100) lock-threshold))
        )
        (ok (if (> risk-percentage u100) u100 risk-percentage))
      )
    err-not-registered
  )
)

