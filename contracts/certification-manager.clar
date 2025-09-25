(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-certified (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-audit-required (err u104))

(define-map farm-registrations
  { farm-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 100),
    size-hectares: uint,
    registration-date: uint,
    active: bool
  }
)

(define-map certifications
  { cert-id: uint }
  {
    farm-id: uint,
    cert-type: (string-ascii 50),
    issue-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    auditor: principal
  }
)

(define-map audit-records
  { audit-id: uint }
  {
    farm-id: uint,
    auditor: principal,
    audit-date: uint,
    compliance-score: uint,
    findings: (string-ascii 200),
    approved: bool
  }
)

(define-map market-access
  { access-id: uint }
  {
    farm-id: uint,
    market-type: (string-ascii 50),
    access-granted: bool,
    grant-date: uint
  }
)

(define-data-var next-farm-id uint u1)
(define-data-var next-cert-id uint u1)
(define-data-var next-audit-id uint u1)
(define-data-var next-access-id uint u1)

(define-public (register-farm (name (string-ascii 100)) (location (string-ascii 100)) (size-hectares uint))
  (let ((farm-id (var-get next-farm-id)))
    (begin
      (map-set farm-registrations
        { farm-id: farm-id }
        {
          owner: tx-sender,
          name: name,
          location: location,
          size-hectares: size-hectares,
          registration-date: stacks-block-height,
          active: true
        }
      )
      (var-set next-farm-id (+ farm-id u1))
      (ok farm-id)
    )
  )
)

(define-public (conduct-audit (farm-id uint) (compliance-score uint) (findings (string-ascii 200)))
  (if (is-eq tx-sender contract-owner)
    (let ((audit-id (var-get next-audit-id)))
      (begin
        (map-set audit-records
          { audit-id: audit-id }
          {
            farm-id: farm-id,
            auditor: tx-sender,
            audit-date: stacks-block-height,
            compliance-score: compliance-score,
            findings: findings,
            approved: (>= compliance-score u80)
          }
        )
        (var-set next-audit-id (+ audit-id u1))
        (ok audit-id)
      )
    )
    err-owner-only
  )
)

(define-public (issue-certificate (farm-id uint) (cert-type (string-ascii 50)) (validity-period uint))
  (if (is-eq tx-sender contract-owner)
    (let 
      (
        (cert-id (var-get next-cert-id))
        (issue-date stacks-block-height)
        (expiry-date (+ stacks-block-height validity-period))
      )
      (begin
        (map-set certifications
          { cert-id: cert-id }
          {
            farm-id: farm-id,
            cert-type: cert-type,
            issue-date: issue-date,
            expiry-date: expiry-date,
            status: "active",
            auditor: tx-sender
          }
        )
        (var-set next-cert-id (+ cert-id u1))
        (ok cert-id)
      )
    )
    err-owner-only
  )
)

(define-public (grant-market-access (farm-id uint) (market-type (string-ascii 50)))
  (if (is-eq tx-sender contract-owner)
    (let ((access-id (var-get next-access-id)))
      (begin
        (map-set market-access
          { access-id: access-id }
          {
            farm-id: farm-id,
            market-type: market-type,
            access-granted: true,
            grant-date: stacks-block-height
          }
        )
        (var-set next-access-id (+ access-id u1))
        (ok access-id)
      )
    )
    err-owner-only
  )
)

(define-public (revoke-certificate (cert-id uint))
  (if (is-eq tx-sender contract-owner)
    (let ((cert (map-get? certifications { cert-id: cert-id })))
      (match cert
        cert-data
        (begin
          (map-set certifications
            { cert-id: cert-id }
            (merge cert-data { status: "revoked" })
          )
          (ok true)
        )
        err-not-found
      )
    )
    err-owner-only
  )
)

(define-read-only (get-farm (farm-id uint))
  (map-get? farm-registrations { farm-id: farm-id })
)

(define-read-only (get-certificate (cert-id uint))
  (map-get? certifications { cert-id: cert-id })
)

(define-read-only (get-audit (audit-id uint))
  (map-get? audit-records { audit-id: audit-id })
)

(define-read-only (get-market-access (access-id uint))
  (map-get? market-access { access-id: access-id })
)

