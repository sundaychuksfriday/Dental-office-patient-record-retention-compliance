;; Dental Office Patient Record Retention Compliance Smart Contract
;; Manages patient record lifecycle, retention periods, and compliance verification

;; Define constants for retention periods (in blocks, approximately 10 minutes per block)
;; 6 years = approximately 315,360 blocks at 10 min/block average
(define-constant RETENTION-PERIOD-BLOCKS u315360)
(define-constant ARCHIVED-RETENTION-BLOCKS u315360)

;; Error codes
(define-constant ERR-UNAUTHORIZED u1)
(define-constant ERR-RECORD-NOT-FOUND u2)
(define-constant ERR-INVALID-STATUS u3)
(define-constant ERR-RETENTION-NOT-MET u4)
(define-constant ERR-RECORD-EXISTS u5)
(define-constant ERR-INSUFFICIENT-TIME-PASSED u6)

;; Record status constants
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-ARCHIVED "archived")
(define-constant STATUS-DESTRUCTION-READY "destruction-ready")
(define-constant STATUS-DESTROYED "destroyed")

;; Data structures
;; Patient record map: record-id -> record-data
(define-map patient-records
  { record-id: (string-ascii 256) }
  {
    patient-id: (buff 256),
    creation-block: uint,
    record-type: (string-ascii 64),
    status: (string-ascii 32),
    storage-location: (string-ascii 256),
    archive-block: uint,
    destruction-block: uint,
    administrator: principal
  }
)

;; Storage tracking map
(define-map storage-info
  { storage-id: (string-ascii 256) }
  {
    location-name: (string-ascii 256),
    record-count: uint,
    last-verified: uint
  }
)

;; Compliance audit log: block number -> event details
(define-map compliance-log
  { event-id: uint }
  {
    record-id: (string-ascii 256),
    event-type: (string-ascii 64),
    event-block: uint,
    administrator: principal
  }
)

;; Global counter for audit events
(define-data-var audit-event-counter uint u0)

;; Admin list for record management
(define-data-var admin-list (list 100 principal) (list tx-sender))

;; Register a new patient record
(define-public (register-record
  (record-id (string-ascii 256))
  (patient-id (buff 256))
  (record-type (string-ascii 64))
  (storage-location (string-ascii 256))
)
  (begin
    ;; Verify caller is authorized admin
    (asserts! (is-admin tx-sender) (err ERR-UNAUTHORIZED))
    
    ;; Check if record already exists
    (asserts! (is-none (map-get? patient-records { record-id: record-id })) (err ERR-RECORD-EXISTS))
    
    ;; Create new record with active status
    (map-set patient-records
      { record-id: record-id }
      {
        patient-id: patient-id,
        creation-block: block-height,
        record-type: record-type,
        status: STATUS-ACTIVE,
        storage-location: storage-location,
        archive-block: u0,
        destruction-block: u0,
        administrator: tx-sender
      }
    )
    
    ;; Log audit event
    (log-audit-event record-id "record-registered")
    
    (ok true)
  )
)

;; Archive a patient record
(define-public (archive-record (record-id (string-ascii 256)))
  (begin
    ;; Verify caller is authorized admin
    (asserts! (is-admin tx-sender) (err ERR-UNAUTHORIZED))
    
    ;; Get record
    (let ((record (unwrap! (map-get? patient-records { record-id: record-id }) (err ERR-RECORD-NOT-FOUND))))
      (begin
        ;; Verify record is in active status
        (asserts! (is-eq (get status record) STATUS-ACTIVE) (err ERR-INVALID-STATUS))
        
        ;; Update record to archived status
        (map-set patient-records
          { record-id: record-id }
          (merge record {
            status: STATUS-ARCHIVED,
            archive-block: block-height
          })
        )
        
        ;; Log audit event
        (log-audit-event record-id "record-archived")
        
        (ok true)
      )
    )
  )
)

;; Check if a record meets retention compliance
(define-public (check-retention-compliance (record-id (string-ascii 256)))
  (let ((record (unwrap! (map-get? patient-records { record-id: record-id }) (err ERR-RECORD-NOT-FOUND))))
    (begin
      ;; Calculate blocks elapsed since creation
      (let ((blocks-elapsed (- block-height (get creation-block record))))
        (begin
          ;; For archived records, check from archive date
          (let ((check-blocks (if (is-eq (get status record) STATUS-ARCHIVED)
            (- block-height (get archive-block record))
            (- block-height (get creation-block record))
          )))
            (begin
              ;; Verify retention period is met
              (asserts! (>= check-blocks RETENTION-PERIOD-BLOCKS) (err ERR-RETENTION-NOT-MET))
              (ok true)
            )
          )
        )
      )
    )
  )
)

;; Mark record as ready for destruction
(define-public (mark-for-destruction (record-id (string-ascii 256)))
  (begin
    ;; Verify caller is authorized admin
    (asserts! (is-admin tx-sender) (err ERR-UNAUTHORIZED))
    
    ;; Get record
    (let ((record (unwrap! (map-get? patient-records { record-id: record-id }) (err ERR-RECORD-NOT-FOUND))))
      (begin
        ;; Verify retention compliance first
        (match (check-retention-compliance record-id)
          success (begin
            ;; Update record status to destruction-ready
            (map-set patient-records
              { record-id: record-id }
              (merge record {
                status: STATUS-DESTRUCTION-READY
              })
            )
            
            ;; Log audit event
            (log-audit-event record-id "destruction-authorized")
            
            (ok true)
          )
          error (err error)
        )
      )
    )
  )
)

;; Execute destruction of a record
(define-public (execute-destruction (record-id (string-ascii 256)))
  (begin
    ;; Verify caller is authorized admin
    (asserts! (is-admin tx-sender) (err ERR-UNAUTHORIZED))
    
    ;; Get record
    (let ((record (unwrap! (map-get? patient-records { record-id: record-id }) (err ERR-RECORD-NOT-FOUND))))
      (begin
        ;; Verify record is ready for destruction
        (asserts! (is-eq (get status record) STATUS-DESTRUCTION-READY) (err ERR-INVALID-STATUS))
        
        ;; Update record status to destroyed
        (map-set patient-records
          { record-id: record-id }
          (merge record {
            status: STATUS-DESTROYED,
            destruction-block: block-height
          })
        )
        
        ;; Log audit event
        (log-audit-event record-id "record-destroyed")
        
        (ok true)
      )
    )
  )
)

;; Get record information
(define-read-only (get-record-info (record-id (string-ascii 256)))
  (map-get? patient-records { record-id: record-id })
)

;; Get storage information
(define-read-only (get-storage-info (storage-id (string-ascii 256)))
  (map-get? storage-info { storage-id: storage-id })
)

;; Calculate retention status
(define-read-only (get-retention-status (record-id (string-ascii 256)))
  (let ((record (unwrap! (map-get? patient-records { record-id: record-id }) (err ERR-RECORD-NOT-FOUND))))
    (let ((creation-date (get creation-block record))
          (blocks-elapsed (- block-height creation-date))
          (retention-percentage (/ (* blocks-elapsed u100) RETENTION-PERIOD-BLOCKS)))
      (ok {
        blocks-elapsed: blocks-elapsed,
        retention-period: RETENTION-PERIOD-BLOCKS,
        percentage-complete: retention-percentage,
        eligible-for-destruction: (>= blocks-elapsed RETENTION-PERIOD-BLOCKS)
      })
    )
  )
)

;; Check if caller is admin
(define-read-only (is-admin (caller principal))
  (is-some (index-of (var-get admin-list) caller))
)

;; Log audit event
(define-private (log-audit-event (record-id (string-ascii 256)) (event-type (string-ascii 64)))
  (begin
    (let ((event-id (var-get audit-event-counter)))
      (begin
        (map-set compliance-log
          { event-id: event-id }
          {
            record-id: record-id,
            event-type: event-type,
            event-block: block-height,
            administrator: tx-sender
          }
        )
        (var-set audit-event-counter (+ event-id u1))
      )
    )
  )
)

;; Add admin to whitelist
(define-public (add-admin (new-admin principal))
  (begin
    ;; Verify caller is existing admin
    (asserts! (is-admin tx-sender) (err ERR-UNAUTHORIZED))
    
    ;; Check if admin already exists
    (let ((current-admins (var-get admin-list)))
      (begin
        (asserts! (is-none (index-of current-admins new-admin)) (err ERR-RECORD-EXISTS))
        ;; Log successful admin addition
        (log-audit-event "admin-added" "admin-updated")
        (ok true)
      )
    )
  )
)

;; Get compliance audit log entry
(define-read-only (get-audit-event (event-id uint))
  (map-get? compliance-log { event-id: event-id })
)
