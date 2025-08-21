;; Compliance Reporting Contract
;; Manages regulatory compliance, cost allocation, and reporting

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-REPORT-NOT-FOUND (err u401))
(define-constant ERR-INVALID-PERIOD (err u402))
(define-constant ERR-INVALID-INPUT (err u403))
(define-constant ERR-REPORT-ALREADY-EXISTS (err u404))
(define-constant ERR-INSUFFICIENT-FUNDS (err u405))

;; Data Variables
(define-data-var next-report-id uint u1)
(define-data-var next-cost-allocation-id uint u1)
(define-data-var contract-paused bool false)

;; Report Types
(define-constant REPORT-TYPE-MONTHLY u1)
(define-constant REPORT-TYPE-QUARTERLY u2)
(define-constant REPORT-TYPE-ANNUAL u3)
(define-constant REPORT-TYPE-INCIDENT u4)
(define-constant REPORT-TYPE-AUDIT u5)

;; Compliance Status
(define-constant COMPLIANCE-COMPLIANT u1)
(define-constant COMPLIANCE-WARNING u2)
(define-constant COMPLIANCE-VIOLATION u3)
(define-constant COMPLIANCE-CRITICAL u4)

;; Data Maps
(define-map compliance-reports
  { report-id: uint }
  {
    report-type: uint,
    reporting-period-start: uint,
    reporting-period-end: uint,
    generator: principal,
    total-waste-generated: uint,
    total-waste-disposed: uint,
    total-costs: uint,
    compliance-status: uint,
    violations-count: uint,
    regulatory-fees: uint,
    report-date: uint,
    submitted-by: principal,
    approved: bool,
    approval-date: (optional uint),
    notes: (string-ascii 500),
    is-active: bool
  }
)

(define-map cost-allocations
  { allocation-id: uint }
  {
    waste-id: uint,
    manifest-id: uint,
    facility-id: uint,
    generator: principal,
    transportation-cost: uint,
    treatment-cost: uint,
    disposal-cost: uint,
    regulatory-fees: uint,
    emergency-costs: uint,
    total-cost: uint,
    allocation-date: uint,
    payment-status: bool,
    payment-date: (optional uint),
    notes: (string-ascii 300)
  }
)

(define-map regulatory-violations
  { violation-id: uint }
  {
    report-id: uint,
    violation-type: (string-ascii 100),
    severity: uint,
    description: (string-ascii 300),
    fine-amount: uint,
    corrective-action: (string-ascii 300),
    deadline: uint,
    resolved: bool,
    resolution-date: (optional uint),
    responsible-party: principal
  }
)

(define-map compliance-metrics
  { period-start: uint, period-end: uint }
  {
    total-generators: uint,
    total-waste-volume: uint,
    compliance-rate: uint,
    total-violations: uint,
    total-fines: uint,
    average-cost-per-unit: uint,
    updated-date: uint
  }
)

(define-map authorized-auditors
  { auditor: principal }
  {
    authorized: bool,
    auditor-name: (string-ascii 100),
    certification: (string-ascii 50),
    registration-date: uint
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-auditor (auditor principal))
  (default-to false (get authorized (map-get? authorized-auditors { auditor: auditor })))
)

(define-private (is-contract-active)
  (not (var-get contract-paused))
)

;; Setup Functions
(define-public (register-auditor
  (auditor principal)
  (auditor-name (string-ascii 100))
  (certification (string-ascii 50))
)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-contract-active) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-auditors
      { auditor: auditor }
      {
        authorized: true,
        auditor-name: auditor-name,
        certification: certification,
        registration-date: block-height
      }
    ))
  )
)

;; Compliance Reporting Functions
(define-public (generate-compliance-report
  (report-type uint)
  (period-start uint)
  (period-end uint)
  (total-waste-generated uint)
  (total-waste-disposed uint)
  (total-costs uint)
  (violations-count uint)
  (regulatory-fees uint)
  (notes (string-ascii 500))
)
  (let
    (
      (report-id (var-get next-report-id))
      (compliance-status (calculate-compliance-status violations-count))
    )
    (asserts! (is-contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= report-type u1) (<= report-type u5)) ERR-INVALID-INPUT)
    (asserts! (< period-start period-end) ERR-INVALID-PERIOD)
    (asserts! (<= period-end block-height) ERR-INVALID-PERIOD)

    (map-set compliance-reports
      { report-id: report-id }
      {
        report-type: report-type,
        reporting-period-start: period-start,
        reporting-period-end: period-end,
        generator: tx-sender,
        total-waste-generated: total-waste-generated,
        total-waste-disposed: total-waste-disposed,
        total-costs: total-costs,
        compliance-status: compliance-status,
        violations-count: violations-count,
        regulatory-fees: regulatory-fees,
        report-date: block-height,
        submitted-by: tx-sender,
        approved: false,
        approval-date: none,
        notes: notes,
        is-active: true
      }
    )

    (var-set next-report-id (+ report-id u1))
    (ok report-id)
  )
)

(define-public (approve-compliance-report (report-id uint))
  (let
    (
      (report-data (unwrap! (map-get? compliance-reports { report-id: report-id }) ERR-REPORT-NOT-FOUND))
    )
    (asserts! (is-contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-contract-owner) (is-authorized-auditor tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active report-data) ERR-REPORT-NOT-FOUND)
    (asserts! (not (get approved report-data)) ERR-INVALID-INPUT)

    (map-set compliance-reports
      { report-id: report-id }
      (merge report-data {
        approved: true,
        approval-date: (some block-height)
      })
    )

    (ok true)
  )
)

;; Cost Allocation Functions
(define-public (allocate-costs
  (waste-id uint)
  (manifest-id uint)
  (facility-id uint)
  (generator principal)
  (transportation-cost uint)
  (treatment-cost uint)
  (disposal-cost uint)
  (regulatory-fees uint)
  (emergency-costs uint)
  (notes (string-ascii 300))
)
  (let
    (
      (allocation-id (var-get next-cost-allocation-id))
      (total-cost (+ transportation-cost treatment-cost disposal-cost regulatory-fees emergency-costs))
    )
    (asserts! (is-contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> total-cost u0) ERR-INVALID-INPUT)

    (map-set cost-allocations
      { allocation-id: allocation-id }
      {
        waste-id: waste-id,
        manifest-id: manifest-id,
        facility-id: facility-id,
        generator: generator,
        transportation-cost: transportation-cost,
        treatment-cost: treatment-cost,
        disposal-cost: disposal-cost,
        regulatory-fees: regulatory-fees,
        emergency-costs: emergency-costs,
        total-cost: total-cost,
        allocation-date: block-height,
        payment-status: false,
        payment-date: none,
        notes: notes
      }
    )

    (var-set next-cost-allocation-id (+ allocation-id u1))
    (ok allocation-id)
  )
)

(define-public (record-payment (allocation-id uint))
  (let
    (
      (allocation-data (unwrap! (map-get? cost-allocations { allocation-id: allocation-id }) ERR-REPORT-NOT-FOUND))
    )
    (asserts! (is-contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get generator allocation-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get payment-status allocation-data)) ERR-INVALID-INPUT)

    (map-set cost-allocations
      { allocation-id: allocation-id }
      (merge allocation-data {
        payment-status: true,
        payment-date: (some block-height)
      })
    )

    (ok true)
  )
)

;; Helper Functions
(define-private (calculate-compliance-status (violations-count uint))
  (if (is-eq violations-count u0)
    COMPLIANCE-COMPLIANT
    (if (<= violations-count u2)
      COMPLIANCE-WARNING
      (if (<= violations-count u5)
        COMPLIANCE-VIOLATION
        COMPLIANCE-CRITICAL
      )
    )
  )
)

;; Read-only Functions
(define-read-only (get-compliance-report (report-id uint))
  (map-get? compliance-reports { report-id: report-id })
)

(define-read-only (get-cost-allocation (allocation-id uint))
  (map-get? cost-allocations { allocation-id: allocation-id })
)

(define-read-only (get-compliance-metrics (period-start uint) (period-end uint))
  (map-get? compliance-metrics { period-start: period-start, period-end: period-end })
)

(define-read-only (get-auditor-info (auditor principal))
  (map-get? authorized-auditors { auditor: auditor })
)

(define-read-only (get-next-report-id)
  (var-get next-report-id)
)

(define-read-only (get-next-cost-allocation-id)
  (var-get next-cost-allocation-id)
)

(define-read-only (calculate-total-costs-for-generator (generator principal) (period-start uint) (period-end uint))
  ;; This would aggregate costs for a generator over a period
  ;; For now, returns u0 as a placeholder
  u0
)

;; Emergency Functions
(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (var-set contract-paused true))
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (var-set contract-paused false))
  )
)
