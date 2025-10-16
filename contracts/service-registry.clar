;; ServeCoin - Service Registry Contract
;; Manages community service registration, validation, and tracking

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_SERVICE_NOT_FOUND (err u101))
(define-constant ERR_INVALID_SERVICE_DATA (err u102))
(define-constant ERR_ALREADY_VERIFIED (err u103))
(define-constant ERR_NOT_VALIDATOR (err u104))
(define-constant ERR_VALIDATOR_ALREADY_EXISTS (err u105))
(define-constant ERR_INSUFFICIENT_VALIDATORS (err u106))
(define-constant ERR_INVALID_SERVICE_TYPE (err u107))
(define-constant ERR_INVALID_HOURS (err u108))
(define-constant ERR_SERVICE_EXPIRED (err u109))

;; Service status constants
(define-constant STATUS_PENDING u0)
(define-constant STATUS_IN_PROGRESS u1)
(define-constant STATUS_COMPLETED u2)
(define-constant STATUS_VERIFIED u3)
(define-constant STATUS_REJECTED u4)
(define-constant STATUS_EXPIRED u5)

;; Service type constants
(define-constant SERVICE_ENVIRONMENTAL u1)
(define-constant SERVICE_COMMUNITY_SUPPORT u2)
(define-constant SERVICE_INFRASTRUCTURE u3)
(define-constant SERVICE_EMERGENCY_RESPONSE u4)
(define-constant SERVICE_EDUCATION u5)
(define-constant SERVICE_DIGITAL_SERVICES u6)

;; Validator tier constants
(define-constant VALIDATOR_BASIC u1)
(define-constant VALIDATOR_SENIOR u2)
(define-constant VALIDATOR_EXPERT u3)
(define-constant VALIDATOR_ADMIN u4)

;; Data Variables
(define-data-var next-service-id uint u1)
(define-data-var total-services uint u0)
(define-data-var total-verified-services uint u0)
(define-data-var total-service-hours uint u0)
(define-data-var total-validators uint u0)
(define-data-var verification-threshold uint u2)  ;; Minimum validators needed

;; Service data structure
(define-map services
  { service-id: uint }
  {
    volunteer: principal,
    service-type: uint,
    title: (string-ascii 128),
    description: (string-ascii 512),
    location: (string-ascii 128),
    estimated-hours: uint,
    actual-hours: uint,
    start-date: uint,
    completion-date: uint,
    status: uint,
    verification-count: uint,
    total-validators-needed: uint,
    impact-score: uint,
    evidence-hash: (string-ascii 64),
    notes: (string-ascii 256)
  }
)

;; Validator data structure
(define-map validators
  { validator: principal }
  {
    name: (string-ascii 64),
    contact-info: (string-ascii 128),
    specialization: uint,    ;; Service type specialization
    tier: uint,
    total-verifications: uint,
    successful-verifications: uint,
    registration-date: uint,
    is-active: bool,
    reputation-score: uint
  }
)

;; Service verifications tracking
(define-map service-verifications
  { service-id: uint, validator: principal }
  {
    verification-date: uint,
    approved: bool,
    hours-verified: uint,
    impact-rating: uint,
    comments: (string-ascii 256),
    evidence-reviewed: bool
  }
)

;; User service history
(define-map user-services
  { user: principal }
  { service-ids: (list 100 uint) }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-services: uint,
    verified-services: uint,
    total-hours: uint,
    average-impact-score: uint,
    registration-date: uint,
    reputation-score: uint
  }
)

;; Service type statistics
(define-map service-type-stats
  { service-type: uint }
  {
    total-services: uint,
    verified-services: uint,
    total-hours: uint,
    average-impact-score: uint
  }
)

;; Monthly service statistics
(define-map monthly-stats
  { year: uint, month: uint }
  {
    services-registered: uint,
    services-verified: uint,
    total-hours: uint,
    unique-volunteers: uint
  }
)

;; Private Functions

;; Validate service data
(define-private (validate-service-data (service-type uint) (title (string-ascii 128)) 
                                      (description (string-ascii 512)) (location (string-ascii 128))
                                      (estimated-hours uint))
  (and
    (and (>= service-type SERVICE_ENVIRONMENTAL) (<= service-type SERVICE_DIGITAL_SERVICES))
    (> (len title) u0)
    (> (len description) u10)
    (> (len location) u0)
    (and (>= estimated-hours u1) (<= estimated-hours u168))  ;; 1 hour to 1 week max
  )
)

;; Get user's service list
(define-private (get-user-service-list (user principal))
  (default-to (list) (get service-ids (map-get? user-services { user: user })))
)

;; Add service to user's list
(define-private (add-service-to-user (user principal) (service-id uint))
  (let ((current-list (get-user-service-list user)))
    (map-set user-services
      { user: user }
      { service-ids: (unwrap! (as-max-len? (append current-list service-id) u100) false) }
    )
  )
)

;; Calculate impact score based on service type and hours
(define-private (calculate-impact-score (service-type uint) (hours uint))
  (let ((base-multiplier (if (is-eq service-type SERVICE_EMERGENCY_RESPONSE)
                             u50
                             (if (is-eq service-type SERVICE_EDUCATION)
                                 u40
                                 (if (is-eq service-type SERVICE_ENVIRONMENTAL)
                                     u35
                                     (if (is-eq service-type SERVICE_COMMUNITY_SUPPORT)
                                         u30
                                         (if (is-eq service-type SERVICE_INFRASTRUCTURE)
                                             u25
                                             (if (is-eq service-type SERVICE_DIGITAL_SERVICES)
                                                 u20
                                                 u20))))))))
    (* hours base-multiplier)
  )
)

;; Update service type statistics
(define-private (update-service-type-stats (service-type uint) (hours uint) (impact-score uint))
  (let ((current-stats (default-to
                        { total-services: u0, verified-services: u0, total-hours: u0, average-impact-score: u0 }
                        (map-get? service-type-stats { service-type: service-type }))))
    (map-set service-type-stats
      { service-type: service-type }
      {
        total-services: (+ (get total-services current-stats) u1),
        verified-services: (get verified-services current-stats),
        total-hours: (+ (get total-hours current-stats) hours),
        average-impact-score: (/ (+ (* (get average-impact-score current-stats) (get total-services current-stats)) impact-score)
                                (+ (get total-services current-stats) u1))
      }
    )
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (hours uint) (impact-score uint) (is-verified bool))
  (let ((current-stats (default-to
                        { total-services: u0, verified-services: u0, total-hours: u0, 
                          average-impact-score: u0, registration-date: stacks-block-height, reputation-score: u100 }
                        (map-get? user-stats { user: user }))))
    (map-set user-stats
      { user: user }
      {
        total-services: (+ (get total-services current-stats) u1),
        verified-services: (+ (get verified-services current-stats) (if is-verified u1 u0)),
        total-hours: (+ (get total-hours current-stats) hours),
        average-impact-score: (/ (+ (* (get average-impact-score current-stats) (get total-services current-stats)) impact-score)
                                (+ (get total-services current-stats) u1)),
        registration-date: (get registration-date current-stats),
        reputation-score: (let ((new-score (+ (get reputation-score current-stats) (if is-verified u10 u5))))
                            (if (<= new-score u999) new-score u999))
      }
    )
  )
)

;; Check if user is authorized validator
(define-private (is-authorized-validator (validator principal))
  (match (map-get? validators { validator: validator })
    validator-data (get is-active validator-data)
    false
  )
)

;; Public Functions

;; Register a new validator
(define-public (register-validator (validator principal) (name (string-ascii 64)) 
                                  (contact-info (string-ascii 128)) (specialization uint) (tier uint))
  (begin
    ;; Only contract owner can register validators
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    ;; Check if validator doesn't already exist
    (asserts! (is-none (map-get? validators { validator: validator })) ERR_VALIDATOR_ALREADY_EXISTS)
    
    ;; Validate input data
    (asserts! (and (> (len name) u0) (> (len contact-info) u0)) ERR_INVALID_SERVICE_DATA)
    (asserts! (and (>= specialization SERVICE_ENVIRONMENTAL) (<= specialization SERVICE_DIGITAL_SERVICES)) ERR_INVALID_SERVICE_TYPE)
    (asserts! (and (>= tier VALIDATOR_BASIC) (<= tier VALIDATOR_ADMIN)) ERR_INVALID_SERVICE_DATA)
    
    ;; Create validator record
    (map-set validators
      { validator: validator }
      {
        name: name,
        contact-info: contact-info,
        specialization: specialization,
        tier: tier,
        total-verifications: u0,
        successful-verifications: u0,
        registration-date: stacks-block-height,
        is-active: true,
        reputation-score: u100
      }
    )
    
    ;; Update validator count
    (var-set total-validators (+ (var-get total-validators) u1))
    
    (ok true)
  )
)

;; Register a new service activity
(define-public (register-service-activity (service-type uint) (title (string-ascii 128))
                                         (description (string-ascii 512)) (location (string-ascii 128))
                                         (estimated-hours uint) (evidence-hash (string-ascii 64)))
  (let ((service-id (var-get next-service-id))
        (impact-score (calculate-impact-score service-type estimated-hours)))
    
    ;; Validate service data
    (asserts! (validate-service-data service-type title description location estimated-hours) ERR_INVALID_SERVICE_DATA)
    (asserts! (> (len evidence-hash) u0) ERR_INVALID_SERVICE_DATA)
    
    ;; Create service record
    (map-set services
      { service-id: service-id }
      {
        volunteer: tx-sender,
        service-type: service-type,
        title: title,
        description: description,
        location: location,
        estimated-hours: estimated-hours,
        actual-hours: u0,
        start-date: stacks-block-height,
        completion-date: u0,
        status: STATUS_PENDING,
        verification-count: u0,
        total-validators-needed: (var-get verification-threshold),
        impact-score: impact-score,
        evidence-hash: evidence-hash,
        notes: ""
      }
    )
    
    ;; Add to user's service list
    (add-service-to-user tx-sender service-id)
    
    ;; Update statistics
    (update-service-type-stats service-type estimated-hours impact-score)
    (update-user-stats tx-sender estimated-hours impact-score false)
    
    ;; Update counters
    (var-set next-service-id (+ service-id u1))
    (var-set total-services (+ (var-get total-services) u1))
    
    (ok service-id)
  )
)

;; Update service status (volunteer can mark as completed)
(define-public (update-service-status (service-id uint) (new-status uint) (actual-hours uint) (notes (string-ascii 256)))
  (let ((service-data (unwrap! (map-get? services { service-id: service-id }) ERR_SERVICE_NOT_FOUND)))
    
    ;; Only service volunteer can update
    (asserts! (is-eq tx-sender (get volunteer service-data)) ERR_NOT_AUTHORIZED)
    
    ;; Validate status transition
    (asserts! (<= new-status STATUS_EXPIRED) ERR_INVALID_SERVICE_DATA)
    (asserts! (or (is-eq new-status STATUS_IN_PROGRESS) (is-eq new-status STATUS_COMPLETED)) ERR_INVALID_SERVICE_DATA)
    
    ;; Validate hours if marking completed
    (if (is-eq new-status STATUS_COMPLETED)
        (asserts! (and (> actual-hours u0) (<= actual-hours u168)) ERR_INVALID_HOURS)
        true
    )
    
    ;; Update service
    (map-set services
      { service-id: service-id }
      (merge service-data {
        status: new-status,
        actual-hours: (if (is-eq new-status STATUS_COMPLETED) actual-hours (get actual-hours service-data)),
        completion-date: (if (is-eq new-status STATUS_COMPLETED) stacks-block-height (get completion-date service-data)),
        notes: notes
      })
    )
    
    (ok true)
  )
)

;; Verify a completed service (validators only)
(define-public (verify-service (service-id uint) (approved bool) (hours-verified uint) 
                              (impact-rating uint) (comments (string-ascii 256)))
  (let ((service-data (unwrap! (map-get? services { service-id: service-id }) ERR_SERVICE_NOT_FOUND))
        (validator-data (unwrap! (map-get? validators { validator: tx-sender }) ERR_NOT_VALIDATOR))
        (existing-verification (map-get? service-verifications { service-id: service-id, validator: tx-sender })))
    
    ;; Verify validator is authorized and active
    (asserts! (get is-active validator-data) ERR_NOT_AUTHORIZED)
    
    ;; Check if service is completed
    (asserts! (is-eq (get status service-data) STATUS_COMPLETED) ERR_INVALID_SERVICE_DATA)
    
    ;; Check if validator hasn't already verified this service
    (asserts! (is-none existing-verification) ERR_ALREADY_VERIFIED)
    
    ;; Validate verification data
    (asserts! (and (>= impact-rating u1) (<= impact-rating u10)) ERR_INVALID_SERVICE_DATA)
    (asserts! (<= hours-verified (get actual-hours service-data)) ERR_INVALID_HOURS)
    
    ;; Record verification
    (map-set service-verifications
      { service-id: service-id, validator: tx-sender }
      {
        verification-date: stacks-block-height,
        approved: approved,
        hours-verified: hours-verified,
        impact-rating: impact-rating,
        comments: comments,
        evidence-reviewed: true
      }
    )
    
    ;; Update service verification count
    (let ((new-verification-count (+ (get verification-count service-data) u1)))
      (map-set services
        { service-id: service-id }
        (merge service-data { 
          verification-count: new-verification-count,
          status: (if (and approved (>= new-verification-count (get total-validators-needed service-data)))
                     STATUS_VERIFIED
                     (get status service-data))
        })
      )
      
      ;; Update global statistics if verified
      (if (and approved (>= new-verification-count (get total-validators-needed service-data)))
          (begin
            (var-set total-verified-services (+ (var-get total-verified-services) u1))
            (var-set total-service-hours (+ (var-get total-service-hours) hours-verified))
            (update-user-stats (get volunteer service-data) hours-verified (get impact-score service-data) true)
          )
          true
      )
    )
    
    ;; Update validator statistics
    (map-set validators
      { validator: tx-sender }
      (merge validator-data {
        total-verifications: (+ (get total-verifications validator-data) u1),
        successful-verifications: (+ (get successful-verifications validator-data) (if approved u1 u0))
      })
    )
    
    (ok true)
  )
)

;; Deactivate validator (admin only)
(define-public (deactivate-validator (validator principal))
  (let ((validator-data (unwrap! (map-get? validators { validator: validator }) ERR_NOT_VALIDATOR)))
    ;; Only contract owner can deactivate validators
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    ;; Update validator status
    (map-set validators
      { validator: validator }
      (merge validator-data { is-active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get service information
(define-read-only (get-service-info (service-id uint))
  (map-get? services { service-id: service-id })
)

;; Get validator information
(define-read-only (get-validator-info (validator principal))
  (map-get? validators { validator: validator })
)

;; Get user services
(define-read-only (get-user-services (user principal))
  (map-get? user-services { user: user })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get service verification details
(define-read-only (get-service-verification (service-id uint) (validator principal))
  (map-get? service-verifications { service-id: service-id, validator: validator })
)

;; Get service type statistics
(define-read-only (get-service-type-stats (service-type uint))
  (map-get? service-type-stats { service-type: service-type })
)

;; Get system statistics
(define-read-only (get-system-stats)
  {
    total-services: (var-get total-services),
    total-verified-services: (var-get total-verified-services),
    total-service-hours: (var-get total-service-hours),
    total-validators: (var-get total-validators),
    verification-threshold: (var-get verification-threshold),
    next-service-id: (var-get next-service-id)
  }
)

;; Check if service is verified
(define-read-only (is-service-verified (service-id uint))
  (match (map-get? services { service-id: service-id })
    service-data (is-eq (get status service-data) STATUS_VERIFIED)
    false
  )
)

;; Check if user is active validator
(define-read-only (is-active-validator (validator principal))
  (is-authorized-validator validator)
)

;; Get monthly statistics
(define-read-only (get-monthly-stats (year uint) (month uint))
  (map-get? monthly-stats { year: year, month: month })
)

