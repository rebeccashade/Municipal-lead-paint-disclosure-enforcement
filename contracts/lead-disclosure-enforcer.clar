;; title: lead-disclosure-enforcer
;; version: 1.0.0
;; summary: Municipal lead paint disclosure enforcement and compliance tracking
;; description: Require disclosure forms, verify pamphlet distribution, track compliance,
;;              investigate violations, and protect tenant health in pre-1978 housing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-property-not-eligible (err u105))

;; Disclosure status codes
(define-constant status-pending u0)
(define-constant status-compliant u1)
(define-constant status-violation u2)
(define-constant status-resolved u3)
(define-constant status-under-review u4)

;; Violation types
(define-constant violation-no-disclosure u1)
(define-constant violation-no-pamphlet u2)
(define-constant violation-incomplete-form u3)
(define-constant violation-false-info u4)

;; Property era (for eligibility)
(define-constant built-pre-1978 true)
(define-constant built-post-1978 false)

;; Data Variables
(define-data-var disclosure-counter uint u0)
(define-data-var violation-counter uint u0)
(define-data-var inspection-counter uint u0)

;; Data Maps

;; Property registrations: track properties subject to disclosure requirements
(define-map property-registry
    { property-id: (string-ascii 128) }
    {
        address: (string-ascii 256),
        built-year: uint,
        owner: principal,
        requires-disclosure: bool,
        registered-at: uint
    }
)

;; Disclosure records: track disclosure form submissions
(define-map disclosure-records
    { disclosure-id: uint }
    {
        property-id: (string-ascii 128),
        transaction-date: uint,
        seller: principal,
        buyer: (optional principal),
        agent: (optional principal),
        lead-present: bool,
        lead-unknown: bool,
        records-available: bool,
        pamphlet-provided: bool,
        all-signatures: bool,
        submitted-by: principal,
        submission-date: uint,
        status: uint
    }
)

;; EPA pamphlet distribution tracking
(define-map pamphlet-distribution
    { distribution-id: uint }
    {
        property-id: (string-ascii 128),
        recipient: principal,
        distributor: principal,
        distribution-date: uint,
        acknowledgment-received: bool,
        acknowledgment-date: (optional uint)
    }
)

;; Violation records: track non-compliance citations
(define-map violation-records
    { violation-id: uint }
    {
        property-id: (string-ascii 128),
        violation-type: uint,
        description: (string-utf8 500),
        cited-party: principal,
        citation-date: uint,
        penalty-amount: uint,
        corrective-action: (string-utf8 500),
        resolution-date: (optional uint),
        resolved: bool,
        issued-by: principal
    }
)

;; Inspection records: track lead inspections and risk assessments
(define-map inspection-records
    { inspection-id: uint }
    {
        property-id: (string-ascii 128),
        inspection-type: (string-ascii 64),
        inspector: principal,
        inspection-date: uint,
        lead-found: bool,
        hazard-level: (string-ascii 32),
        report-url: (string-ascii 256),
        recommendations: (string-utf8 500)
    }
)

;; Authorized enforcement officers
(define-map enforcement-officers
    { officer: principal }
    { authorized: bool, badge-number: (string-ascii 32), added-at: uint }
)

;; Property compliance statistics
(define-map property-compliance
    { property-id: (string-ascii 128) }
    {
        total-disclosures: uint,
        total-violations: uint,
        total-inspections: uint,
        compliant: bool,
        last-disclosure-date: (optional uint)
    }
)

;; Public Functions

;; Add enforcement officer
(define-public (add-officer (officer principal) (badge-number (string-ascii 32)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set enforcement-officers
            { officer: officer }
            { authorized: true, badge-number: badge-number, added-at: block-height }
        ))
    )
)

;; Remove enforcement officer
(define-public (remove-officer (officer principal))
    (let
        (
            (officer-record (unwrap! (map-get? enforcement-officers { officer: officer }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set enforcement-officers
            { officer: officer }
            (merge officer-record { authorized: false })
        ))
    )
)

;; Register property
(define-public (register-property
    (property-id (string-ascii 128))
    (address (string-ascii 256))
    (built-year uint)
    (owner principal)
)
    (begin
        (asserts! (is-officer-or-owner tx-sender) err-unauthorized)
        (let
            (
                (requires-disclosure (< built-year u1978))
            )
            (map-set property-registry
                { property-id: property-id }
                {
                    address: address,
                    built-year: built-year,
                    owner: owner,
                    requires-disclosure: requires-disclosure,
                    registered-at: block-height
                }
            )
            (map-set property-compliance
                { property-id: property-id }
                {
                    total-disclosures: u0,
                    total-violations: u0,
                    total-inspections: u0,
                    compliant: true,
                    last-disclosure-date: none
                }
            )
            (ok requires-disclosure)
        )
    )
)

;; Submit disclosure form
(define-public (submit-disclosure-form
    (property-id (string-ascii 128))
    (seller principal)
    (buyer (optional principal))
    (agent (optional principal))
    (lead-present bool)
    (lead-unknown bool)
    (records-available bool)
    (pamphlet-provided bool)
    (all-signatures bool)
)
    (let
        (
            (disclosure-id (+ (var-get disclosure-counter) u1))
            (property (unwrap! (map-get? property-registry { property-id: property-id }) err-not-found))
            (compliance (unwrap! (map-get? property-compliance { property-id: property-id }) err-not-found))
        )
        (asserts! (get requires-disclosure property) err-property-not-eligible)
        (asserts! (is-officer-or-owner tx-sender) err-unauthorized)
        (let
            (
                (is-compliant (and pamphlet-provided all-signatures))
                (initial-status (if is-compliant status-compliant status-under-review))
            )
            (map-set disclosure-records
                { disclosure-id: disclosure-id }
                {
                    property-id: property-id,
                    transaction-date: block-height,
                    seller: seller,
                    buyer: buyer,
                    agent: agent,
                    lead-present: lead-present,
                    lead-unknown: lead-unknown,
                    records-available: records-available,
                    pamphlet-provided: pamphlet-provided,
                    all-signatures: all-signatures,
                    submitted-by: tx-sender,
                    submission-date: block-height,
                    status: initial-status
                }
            )
            (var-set disclosure-counter disclosure-id)
            (map-set property-compliance
                { property-id: property-id }
                (merge compliance {
                    total-disclosures: (+ (get total-disclosures compliance) u1),
                    last-disclosure-date: (some block-height)
                })
            )
            (ok disclosure-id)
        )
    )
)

;; Verify pamphlet distribution
(define-public (verify-pamphlet-distribution
    (property-id (string-ascii 128))
    (recipient principal)
    (acknowledgment-received bool)
)
    (let
        (
            (disclosure-id (var-get disclosure-counter))
        )
        (asserts! (is-officer-or-owner tx-sender) err-unauthorized)
        (ok (map-set pamphlet-distribution
            { distribution-id: disclosure-id }
            {
                property-id: property-id,
                recipient: recipient,
                distributor: tx-sender,
                distribution-date: block-height,
                acknowledgment-received: acknowledgment-received,
                acknowledgment-date: (if acknowledgment-received (some block-height) none)
            }
        ))
    )
)

;; Issue violation
(define-public (issue-violation
    (property-id (string-ascii 128))
    (violation-type uint)
    (description (string-utf8 500))
    (cited-party principal)
    (penalty-amount uint)
    (corrective-action (string-utf8 500))
)
    (let
        (
            (violation-id (+ (var-get violation-counter) u1))
            (compliance (unwrap! (map-get? property-compliance { property-id: property-id }) err-not-found))
        )
        (asserts! (is-authorized-officer tx-sender) err-unauthorized)
        (asserts! (or (is-eq violation-type violation-no-disclosure)
                     (or (is-eq violation-type violation-no-pamphlet)
                         (or (is-eq violation-type violation-incomplete-form)
                             (is-eq violation-type violation-false-info)))) err-invalid-status)
        (map-set violation-records
            { violation-id: violation-id }
            {
                property-id: property-id,
                violation-type: violation-type,
                description: description,
                cited-party: cited-party,
                citation-date: block-height,
                penalty-amount: penalty-amount,
                corrective-action: corrective-action,
                resolution-date: none,
                resolved: false,
                issued-by: tx-sender
            }
        )
        (var-set violation-counter violation-id)
        (map-set property-compliance
            { property-id: property-id }
            (merge compliance {
                total-violations: (+ (get total-violations compliance) u1),
                compliant: false
            })
        )
        (ok violation-id)
    )
)

;; Resolve violation
(define-public (resolve-violation (violation-id uint))
    (let
        (
            (violation (unwrap! (map-get? violation-records { violation-id: violation-id }) err-not-found))
            (compliance (unwrap! (map-get? property-compliance { property-id: (get property-id violation) }) err-not-found))
        )
        (asserts! (is-authorized-officer tx-sender) err-unauthorized)
        (map-set violation-records
            { violation-id: violation-id }
            (merge violation {
                resolution-date: (some block-height),
                resolved: true
            })
        )
        (let
            (
                (remaining-violations (- (get total-violations compliance) u1))
            )
            (map-set property-compliance
                { property-id: (get property-id violation) }
                (merge compliance {
                    compliant: (is-eq remaining-violations u0)
                })
            )
            (ok true)
        )
    )
)

;; Record inspection
(define-public (record-inspection
    (property-id (string-ascii 128))
    (inspection-type (string-ascii 64))
    (lead-found bool)
    (hazard-level (string-ascii 32))
    (report-url (string-ascii 256))
    (recommendations (string-utf8 500))
)
    (let
        (
            (inspection-id (+ (var-get inspection-counter) u1))
            (compliance (unwrap! (map-get? property-compliance { property-id: property-id }) err-not-found))
        )
        (asserts! (is-authorized-officer tx-sender) err-unauthorized)
        (map-set inspection-records
            { inspection-id: inspection-id }
            {
                property-id: property-id,
                inspection-type: inspection-type,
                inspector: tx-sender,
                inspection-date: block-height,
                lead-found: lead-found,
                hazard-level: hazard-level,
                report-url: report-url,
                recommendations: recommendations
            }
        )
        (var-set inspection-counter inspection-id)
        (map-set property-compliance
            { property-id: property-id }
            (merge compliance {
                total-inspections: (+ (get total-inspections compliance) u1)
            })
        )
        (ok inspection-id)
    )
)

;; Update disclosure status
(define-public (update-disclosure-status (disclosure-id uint) (new-status uint))
    (let
        (
            (disclosure (unwrap! (map-get? disclosure-records { disclosure-id: disclosure-id }) err-not-found))
        )
        (asserts! (is-authorized-officer tx-sender) err-unauthorized)
        (asserts! (or (is-eq new-status status-pending)
                     (or (is-eq new-status status-compliant)
                         (or (is-eq new-status status-violation)
                             (or (is-eq new-status status-resolved)
                                 (is-eq new-status status-under-review))))) err-invalid-status)
        (ok (map-set disclosure-records
            { disclosure-id: disclosure-id }
            (merge disclosure { status: new-status })
        ))
    )
)

;; Read-only Functions

;; Get property information
(define-read-only (get-property-info (property-id (string-ascii 128)))
    (map-get? property-registry { property-id: property-id })
)

;; Get disclosure record
(define-read-only (get-disclosure-record (disclosure-id uint))
    (map-get? disclosure-records { disclosure-id: disclosure-id })
)

;; Get violation record
(define-read-only (get-violation-record (violation-id uint))
    (map-get? violation-records { violation-id: violation-id })
)

;; Get inspection record
(define-read-only (get-inspection-record (inspection-id uint))
    (map-get? inspection-records { inspection-id: inspection-id })
)

;; Get property compliance status
(define-read-only (get-property-compliance (property-id (string-ascii 128)))
    (map-get? property-compliance { property-id: property-id })
)

;; Get pamphlet distribution record
(define-read-only (get-pamphlet-distribution (distribution-id uint))
    (map-get? pamphlet-distribution { distribution-id: distribution-id })
)

;; Check if officer is authorized
(define-read-only (is-officer-authorized (officer principal))
    (match (map-get? enforcement-officers { officer: officer })
        officer-record (get authorized officer-record)
        false
    )
)

;; Get counters
(define-read-only (get-disclosure-counter)
    (var-get disclosure-counter)
)

(define-read-only (get-violation-counter)
    (var-get violation-counter)
)

(define-read-only (get-inspection-counter)
    (var-get inspection-counter)
)

;; Private Functions

;; Check if caller is authorized officer
(define-private (is-authorized-officer (caller principal))
    (match (map-get? enforcement-officers { officer: caller })
        officer-record (get authorized officer-record)
        false
    )
)

;; Check if caller is officer or owner
(define-private (is-officer-or-owner (caller principal))
    (or (is-eq caller contract-owner)
        (is-authorized-officer caller)
    )
)

