;; title: expensive-coat-rack-conversion-date
;; version: 1.0.0
;; summary: Identifies when standing becomes 'that thing I did once'
;; description: This contract tracks the exact moment when a standing desk transitions
;; from an active height-adjustable workstation to an expensive piece of static furniture,
;; monitoring usage frequency decline and calculating the conversion threshold.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-unauthorized (err u201))
(define-constant err-not-initialized (err u202))
(define-constant err-already-initialized (err u203))
(define-constant err-invalid-data (err u204))
(define-constant err-conversion-not-detected (err u205))
(define-constant err-insufficient-history (err u206))

;; Conversion threshold: usage decline of 80% or more
(define-constant conversion-decline-threshold u80)

;; Minimum tracking period: 30 days in blocks (approximately 4320 blocks)
(define-constant minimum-tracking-period u4320)

;; Reference period for comparison: 14 days in blocks
(define-constant reference-period u2016)

;; Maximum purchase price tracking (in micro-STX)
(define-constant max-purchase-price u100000000000)

;; data vars
;;
(define-data-var total-tracked-desks uint u0)
(define-data-var total-converted-desks uint u0)
(define-data-var contract-enabled bool true)
(define-data-var total-wasted-investment uint u0)

;; data maps
;;

;; Desk initialization and tracking
(define-map desk-tracker
  { owner: principal }
  {
    initialized-at: uint,
    purchase-price: uint,
    initial-usage-frequency: uint,
    current-usage-frequency: uint,
    last-standing-event: uint,
    total-standing-events: uint,
    is-converted: bool,
    conversion-date: uint
  }
)

;; Standing event records
(define-map standing-events
  { owner: principal, event-id: uint }
  {
    event-timestamp: uint,
    duration: uint,
    block-recorded: uint
  }
)

;; Usage frequency tracking by period
(define-map frequency-snapshots
  { owner: principal, period-id: uint }
  {
    period-start: uint,
    period-end: uint,
    events-count: uint,
    average-duration: uint
  }
)

;; Conversion analytics
(define-map conversion-analytics
  { owner: principal }
  {
    decline-percentage: uint,
    cost-per-use: uint,
    days-until-conversion: uint,
    total-standing-time: uint,
    reality-check-score: uint
  }
)

;; Investment tracking
(define-map investment-metrics
  { owner: principal }
  {
    purchase-price: uint,
    total-uses: uint,
    actual-cost-per-use: uint,
    expected-cost-per-use: uint,
    wasted-amount: uint
  }
)

;; public functions
;;

;; Initialize desk tracking with purchase information
(define-public (initialize-tracking (purchase-price uint))
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
    )
    (asserts! (var-get contract-enabled) err-unauthorized)
    (asserts! (is-none (map-get? desk-tracker { owner: caller })) err-already-initialized)
    (asserts! (<= purchase-price max-purchase-price) err-invalid-data)
    (asserts! (> purchase-price u0) err-invalid-data)
    
    (map-set desk-tracker
      { owner: caller }
      {
        initialized-at: current-height,
        purchase-price: purchase-price,
        initial-usage-frequency: u0,
        current-usage-frequency: u0,
        last-standing-event: current-height,
        total-standing-events: u0,
        is-converted: false,
        conversion-date: u0
      }
    )
    
    (map-set conversion-analytics
      { owner: caller }
      {
        decline-percentage: u0,
        cost-per-use: u0,
        days-until-conversion: u0,
        total-standing-time: u0,
        reality-check-score: u100
      }
    )
    
    (map-set investment-metrics
      { owner: caller }
      {
        purchase-price: purchase-price,
        total-uses: u0,
        actual-cost-per-use: u0,
        expected-cost-per-use: (/ purchase-price u1000),
        wasted-amount: u0
      }
    )
    
    (var-set total-tracked-desks (+ (var-get total-tracked-desks) u1))
    (ok true)
  )
)

;; Record a standing event
(define-public (record-standing-event (duration uint))
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
      (tracker (unwrap! (map-get? desk-tracker { owner: caller }) err-not-initialized))
      (event-count (get total-standing-events tracker))
      (metrics (unwrap! (map-get? investment-metrics { owner: caller }) err-not-initialized))
    )
    (asserts! (var-get contract-enabled) err-unauthorized)
    (asserts! (> duration u0) err-invalid-data)
    
    ;; Record the standing event
    (map-set standing-events
      { owner: caller, event-id: event-count }
      {
        event-timestamp: current-height,
        duration: duration,
        block-recorded: current-height
      }
    )
    
    ;; Update tracker
    (map-set desk-tracker
      { owner: caller }
      (merge tracker {
        last-standing-event: current-height,
        total-standing-events: (+ event-count u1)
      })
    )
    
    ;; Update investment metrics
    (let
      (
        (new-total-uses (+ (get total-uses metrics) u1))
        (new-cost-per-use (/ (get purchase-price metrics) new-total-uses))
      )
      (map-set investment-metrics
        { owner: caller }
        (merge metrics {
          total-uses: new-total-uses,
          actual-cost-per-use: new-cost-per-use
        })
      )
    )
    
    ;; Update analytics total standing time
    (match (map-get? conversion-analytics { owner: caller })
      analytics
        (map-set conversion-analytics
          { owner: caller }
          (merge analytics {
            total-standing-time: (+ (get total-standing-time analytics) duration)
          })
        )
      false
    )
    
    (ok true)
  )
)

;; Calculate and update usage frequency
(define-public (update-usage-frequency)
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
      (tracker (unwrap! (map-get? desk-tracker { owner: caller }) err-not-initialized))
      (time-elapsed (- current-height (get initialized-at tracker)))
      (total-events (get total-standing-events tracker))
    )
    (asserts! (var-get contract-enabled) err-unauthorized)
    (asserts! (>= time-elapsed minimum-tracking-period) err-insufficient-history)
    
    ;; Calculate frequency (events per reference period)
    (let
      (
        (frequency (/ (* total-events reference-period) time-elapsed))
      )
      ;; Set initial frequency if not set
      (if (is-eq (get initial-usage-frequency tracker) u0)
        (map-set desk-tracker
          { owner: caller }
          (merge tracker {
            initial-usage-frequency: frequency,
            current-usage-frequency: frequency
          })
        )
        (map-set desk-tracker
          { owner: caller }
          (merge tracker { current-usage-frequency: frequency })
        )
      )
      (ok frequency)
    )
  )
)

;; Check for conversion status
(define-public (check-conversion-status)
  (let
    (
      (caller tx-sender)
      (current-height stacks-block-height)
      (tracker (unwrap! (map-get? desk-tracker { owner: caller }) err-not-initialized))
      (analytics (unwrap! (map-get? conversion-analytics { owner: caller }) err-not-initialized))
      (initial-freq (get initial-usage-frequency tracker))
      (current-freq (get current-usage-frequency tracker))
    )
    (asserts! (var-get contract-enabled) err-unauthorized)
    (asserts! (> initial-freq u0) err-insufficient-history)
    
    ;; Calculate decline percentage
    (let
      (
        (decline (if (>= initial-freq current-freq)
          (/ (* (- initial-freq current-freq) u100) initial-freq)
          u0
        ))
      )
      ;; Update analytics
      (map-set conversion-analytics
        { owner: caller }
        (merge analytics {
          decline-percentage: decline,
          reality-check-score: (if (> u100 decline) (- u100 decline) u0)
        })
      )
      
      ;; Check if conversion threshold is met
      (if (and (>= decline conversion-decline-threshold) (not (get is-converted tracker)))
        (begin
          ;; Mark as converted
          (map-set desk-tracker
            { owner: caller }
            (merge tracker {
              is-converted: true,
              conversion-date: current-height
            })
          )
          
          ;; Calculate days until conversion
          (let
            (
              (days-until (- current-height (get initialized-at tracker)))
            )
            (map-set conversion-analytics
              { owner: caller }
              (merge analytics { days-until-conversion: days-until })
            )
          )
          
          ;; Update counters
          (var-set total-converted-desks (+ (var-get total-converted-desks) u1))
          
          ;; Calculate wasted investment
          (match (map-get? investment-metrics { owner: caller })
            metrics
              (let
                (
                  (expected-uses u1000)
                  (actual-uses (get total-uses metrics))
                  (wasted (if (< actual-uses expected-uses)
                    (/ (* (get purchase-price metrics) (- expected-uses actual-uses)) expected-uses)
                    u0
                  ))
                )
                (map-set investment-metrics
                  { owner: caller }
                  (merge metrics { wasted-amount: wasted })
                )
                (var-set total-wasted-investment (+ (var-get total-wasted-investment) wasted))
              )
            false
          )
          
          (ok true)
        )
        (ok false)
      )
    )
  )
)

;; Admin: toggle contract status
(define-public (toggle-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-enabled (not (var-get contract-enabled)))
    (ok (var-get contract-enabled))
  )
)

;; read only functions
;;

;; Get desk tracker information
(define-read-only (get-desk-tracker (desk-owner principal))
  (map-get? desk-tracker { owner: desk-owner })
)

;; Get conversion status
(define-read-only (get-conversion-status (desk-owner principal))
  (match (map-get? desk-tracker { owner: desk-owner })
    tracker (ok (get is-converted tracker))
    err-not-initialized
  )
)

;; Get conversion analytics
(define-read-only (get-analytics (desk-owner principal))
  (map-get? conversion-analytics { owner: desk-owner })
)

;; Get standing event
(define-read-only (get-standing-event (desk-owner principal) (event-id uint))
  (map-get? standing-events { owner: desk-owner, event-id: event-id })
)

;; Get investment metrics
(define-read-only (get-investment-metrics (desk-owner principal))
  (map-get? investment-metrics { owner: desk-owner })
)

;; Get frequency snapshot
(define-read-only (get-frequency-snapshot (desk-owner principal) (period-id uint))
  (map-get? frequency-snapshots { owner: desk-owner, period-id: period-id })
)

;; Calculate usage decline percentage
(define-read-only (get-usage-decline (desk-owner principal))
  (match (map-get? desk-tracker { owner: desk-owner })
    tracker
      (let
        (
          (initial (get initial-usage-frequency tracker))
          (current (get current-usage-frequency tracker))
        )
        (if (and (> initial u0) (>= initial current))
          (ok (/ (* (- initial current) u100) initial))
          (ok u0)
        )
      )
    err-not-initialized
  )
)

;; Check if converted to coat rack
(define-read-only (is-coat-rack (desk-owner principal))
  (match (map-get? desk-tracker { owner: desk-owner })
    tracker (ok (get is-converted tracker))
    err-not-initialized
  )
)

;; Get total tracked desks
(define-read-only (get-total-tracked)
  (ok (var-get total-tracked-desks))
)

;; Get total converted desks
(define-read-only (get-total-converted)
  (ok (var-get total-converted-desks))
)

;; Get conversion rate percentage
(define-read-only (get-conversion-rate)
  (let
    (
      (total (var-get total-tracked-desks))
      (converted (var-get total-converted-desks))
    )
    (if (> total u0)
      (ok (/ (* converted u100) total))
      (ok u0)
    )
  )
)

;; Get reality check score (0-100, lower is worse)
(define-read-only (get-reality-score (desk-owner principal))
  (match (map-get? conversion-analytics { owner: desk-owner })
    analytics (ok (get reality-check-score analytics))
    err-not-initialized
  )
)

;; Get total wasted investment across all desks
(define-read-only (get-total-wasted-investment)
  (ok (var-get total-wasted-investment))
)

;; Calculate time since last use
(define-read-only (get-time-since-last-use (desk-owner principal))
  (match (map-get? desk-tracker { owner: desk-owner })
    tracker (ok (- stacks-block-height (get last-standing-event tracker)))
    err-not-initialized
  )
)

;; Get contract enabled status
(define-read-only (is-contract-enabled)
  (ok (var-get contract-enabled))
)

