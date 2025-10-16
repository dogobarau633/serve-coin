;; ServeCoin - Token Rewards Contract
;; Manages token distribution, rewards, and community benefits

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_INSUFFICIENT_BALANCE (err u201))
(define-constant ERR_INVALID_AMOUNT (err u202))
(define-constant ERR_TOKEN_TRANSFER_FAILED (err u203))
(define-constant ERR_REWARD_ALREADY_CLAIMED (err u204))
(define-constant ERR_SERVICE_NOT_VERIFIED (err u205))
(define-constant ERR_INVALID_REDEMPTION (err u206))
(define-constant ERR_BENEFIT_NOT_AVAILABLE (err u207))
(define-constant ERR_INSUFFICIENT_TOKENS (err u208))
(define-constant ERR_INVALID_REWARD_RATE (err u209))

;; Token constants
(define-constant TOKEN_NAME "ServeCoin")
(define-constant TOKEN_SYMBOL "SVC")
(define-constant TOKEN_DECIMALS u6)  ;; 6 decimal places
(define-constant TOKEN_MAX_SUPPLY u1000000000000)  ;; 1 million tokens with decimals

;; Reward rate constants (tokens per hour by service type)
(define-constant REWARD_ENVIRONMENTAL u30000000)       ;; 30 tokens/hour
(define-constant REWARD_COMMUNITY_SUPPORT u25000000)   ;; 25 tokens/hour  
(define-constant REWARD_INFRASTRUCTURE u35000000)      ;; 35 tokens/hour
(define-constant REWARD_EMERGENCY_RESPONSE u75000000)  ;; 75 tokens/hour
(define-constant REWARD_EDUCATION u50000000)           ;; 50 tokens/hour
(define-constant REWARD_DIGITAL_SERVICES u40000000)    ;; 40 tokens/hour

;; Benefit type constants
(define-constant BENEFIT_COMMUNITY_CENTER u1)
(define-constant BENEFIT_LIBRARY_ACCESS u2)
(define-constant BENEFIT_PARK_PASS u3)
(define-constant BENEFIT_BUSINESS_DISCOUNT u4)
(define-constant BENEFIT_EVENT_ACCESS u5)
(define-constant BENEFIT_TRAINING_WORKSHOP u6)

;; Data Variables
(define-data-var total-supply uint u0)
(define-data-var token-name (string-ascii 32) TOKEN_NAME)
(define-data-var token-symbol (string-ascii 10) TOKEN_SYMBOL)
(define-data-var token-decimals uint TOKEN_DECIMALS)
(define-data-var total-rewards-distributed uint u0)
(define-data-var total-tokens-redeemed uint u0)
(define-data-var community-fund uint u0)
(define-data-var reward-multiplier uint u100)  ;; Base 100%, can be adjusted

;; Token balances
(define-map token-balances
  { owner: principal }
  { balance: uint }
)

;; Token allowances for transfers
(define-map token-allowances
  { owner: principal, spender: principal }
  { allowance: uint }
)

;; Reward claims tracking
(define-map reward-claims
  { service-id: uint }
  {
    claimer: principal,
    amount: uint,
    claim-date: uint,
    service-type: uint,
    verified-hours: uint
  }
)

;; User reward statistics
(define-map user-rewards
  { user: principal }
  {
    total-earned: uint,
    total-redeemed: uint,
    total-transfers-sent: uint,
    total-transfers-received: uint,
    first-reward-date: uint,
    reward-streak: uint
  }
)

;; Community benefits catalog
(define-map community-benefits
  { benefit-id: uint }
  {
    title: (string-ascii 128),
    description: (string-ascii 256),
    cost-tokens: uint,
    provider: principal,
    available-quantity: uint,
    total-redeemed: uint,
    is-active: bool,
    expiry-date: uint
  }
)

;; Benefit redemptions
(define-map benefit-redemptions
  { redemption-id: uint, user: principal }
  {
    benefit-id: uint,
    tokens-spent: uint,
    redemption-date: uint,
    status: uint,  ;; 1=pending, 2=confirmed, 3=used, 4=expired
    confirmation-code: (string-ascii 40)
  }
)

;; Token transfer history
(define-map transfer-history
  { transfer-id: uint }
  {
    from: principal,
    to: principal,
    amount: uint,
    transfer-date: uint,
    memo: (string-ascii 128)
  }
)

;; Monthly token statistics
(define-map monthly-token-stats
  { year: uint, month: uint }
  {
    tokens-distributed: uint,
    tokens-redeemed: uint,
    active-users: uint,
    total-transfers: uint
  }
)

;; Counters
(define-data-var next-redemption-id uint u1)
(define-data-var next-transfer-id uint u1)
(define-data-var next-benefit-id uint u1)

;; Private Functions

;; Get token balance for user
(define-private (get-balance (owner principal))
  (default-to u0 (get balance (map-get? token-balances { owner: owner })))
)

;; Set token balance for user
(define-private (set-balance (owner principal) (new-balance uint))
  (map-set token-balances { owner: owner } { balance: new-balance })
)

;; Calculate reward based on service type and hours
(define-private (calculate-service-reward (service-type uint) (hours uint))
  (let ((base-rate (if (is-eq service-type u4)
                       REWARD_EMERGENCY_RESPONSE  ;; Emergency Response
                       (if (is-eq service-type u5)
                           REWARD_EDUCATION       ;; Education
                           (if (is-eq service-type u6)
                               REWARD_DIGITAL_SERVICES  ;; Digital Services
                               (if (is-eq service-type u3)
                                   REWARD_INFRASTRUCTURE  ;; Infrastructure
                                   (if (is-eq service-type u1)
                                       REWARD_ENVIRONMENTAL  ;; Environmental
                                       (if (is-eq service-type u2)
                                           REWARD_COMMUNITY_SUPPORT  ;; Community Support
                                           REWARD_COMMUNITY_SUPPORT)))))))  ;; Default
        (multiplier (var-get reward-multiplier)))
    (/ (* base-rate hours multiplier) u100)
  )
)

;; Update user reward statistics
(define-private (update-user-rewards (user principal) (earned uint) (is-first-reward bool))
  (let ((current-stats (default-to
                        { total-earned: u0, total-redeemed: u0, total-transfers-sent: u0, 
                          total-transfers-received: u0, first-reward-date: u0, reward-streak: u0 }
                        (map-get? user-rewards { user: user }))))
    (map-set user-rewards
      { user: user }
      {
        total-earned: (+ (get total-earned current-stats) earned),
        total-redeemed: (get total-redeemed current-stats),
        total-transfers-sent: (get total-transfers-sent current-stats),
        total-transfers-received: (get total-transfers-received current-stats),
        first-reward-date: (if is-first-reward stacks-block-height (get first-reward-date current-stats)),
        reward-streak: (+ (get reward-streak current-stats) u1)
      }
    )
  )
)

;; Generate confirmation code for benefit redemption
(define-private (generate-confirmation-code (user principal) (benefit-id uint))
  ;; Simplified confirmation code generation
  (int-to-ascii (+ (* benefit-id u1000) (mod stacks-block-height u1000)))
)

;; Mint new tokens (internal function)
(define-private (mint-tokens (recipient principal) (amount uint))
  (let ((current-balance (get-balance recipient))
        (new-total-supply (+ (var-get total-supply) amount)))
    ;; Check max supply limit
    (if (<= new-total-supply TOKEN_MAX_SUPPLY)
        (begin
          (set-balance recipient (+ current-balance amount))
          (var-set total-supply new-total-supply)
          true
        )
        false
    )
  )
)

;; Burn tokens (internal function)
(define-private (burn-tokens (owner principal) (amount uint))
  (let ((current-balance (get-balance owner)))
    (if (>= current-balance amount)
        (begin
          (set-balance owner (- current-balance amount))
          (var-set total-supply (- (var-get total-supply) amount))
          true
        )
        false
    )
  )
)

;; Public Functions

;; Claim reward for verified service
(define-public (claim-service-reward (service-id uint) (service-type uint) (verified-hours uint))
  (let ((reward-amount (calculate-service-reward service-type verified-hours))
        (existing-claim (map-get? reward-claims { service-id: service-id })))
    
    ;; Check if reward hasn't been claimed already
    (asserts! (is-none existing-claim) ERR_REWARD_ALREADY_CLAIMED)
    
    ;; Validate inputs
    (asserts! (and (> verified-hours u0) (<= verified-hours u168)) ERR_INVALID_AMOUNT)
    (asserts! (and (>= service-type u1) (<= service-type u6)) ERR_INVALID_AMOUNT)
    
    ;; Mint reward tokens
    (asserts! (mint-tokens tx-sender reward-amount) ERR_TOKEN_TRANSFER_FAILED)
    
    ;; Record the claim
    (map-set reward-claims
      { service-id: service-id }
      {
        claimer: tx-sender,
        amount: reward-amount,
        claim-date: stacks-block-height,
        service-type: service-type,
        verified-hours: verified-hours
      }
    )
    
    ;; Update statistics
    (let ((is-first-reward (is-eq (get-balance tx-sender) reward-amount)))
      (update-user-rewards tx-sender reward-amount is-first-reward)
    )
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))
    
    (ok reward-amount)
  )
)

;; Transfer tokens between users
(define-public (transfer-tokens (recipient principal) (amount uint) (memo (string-ascii 128)))
  (let ((sender-balance (get-balance tx-sender))
        (recipient-balance (get-balance recipient))
        (transfer-id (var-get next-transfer-id)))
    
    ;; Validate transfer
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (not (is-eq tx-sender recipient)) ERR_INVALID_AMOUNT)
    
    ;; Execute transfer
    (set-balance tx-sender (- sender-balance amount))
    (set-balance recipient (+ recipient-balance amount))
    
    ;; Record transfer
    (map-set transfer-history
      { transfer-id: transfer-id }
      {
        from: tx-sender,
        to: recipient,
        amount: amount,
        transfer-date: stacks-block-height,
        memo: memo
      }
    )
    
    ;; Update transfer counter
    (var-set next-transfer-id (+ transfer-id u1))
    
    ;; Update user statistics
    (let ((sender-stats (default-to
                         { total-earned: u0, total-redeemed: u0, total-transfers-sent: u0, 
                           total-transfers-received: u0, first-reward-date: u0, reward-streak: u0 }
                         (map-get? user-rewards { user: tx-sender })))
          (recipient-stats (default-to
                            { total-earned: u0, total-redeemed: u0, total-transfers-sent: u0, 
                              total-transfers-received: u0, first-reward-date: u0, reward-streak: u0 }
                            (map-get? user-rewards { user: recipient }))))
      (map-set user-rewards
        { user: tx-sender }
        (merge sender-stats { total-transfers-sent: (+ (get total-transfers-sent sender-stats) amount) })
      )
      (map-set user-rewards
        { user: recipient }
        (merge recipient-stats { total-transfers-received: (+ (get total-transfers-received recipient-stats) amount) })
      )
    )
    
    (ok true)
  )
)

;; Add community benefit (admin only)
(define-public (add-community-benefit (title (string-ascii 128)) (description (string-ascii 256))
                                     (cost-tokens uint) (available-quantity uint) (expiry-date uint))
  (let ((benefit-id (var-get next-benefit-id)))
    ;; Only contract owner can add benefits
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    ;; Validate input
    (asserts! (and (> (len title) u0) (> (len description) u0)) ERR_INVALID_AMOUNT)
    (asserts! (and (> cost-tokens u0) (> available-quantity u0)) ERR_INVALID_AMOUNT)
    (asserts! (> expiry-date stacks-block-height) ERR_INVALID_AMOUNT)
    
    ;; Add benefit
    (map-set community-benefits
      { benefit-id: benefit-id }
      {
        title: title,
        description: description,
        cost-tokens: cost-tokens,
        provider: tx-sender,
        available-quantity: available-quantity,
        total-redeemed: u0,
        is-active: true,
        expiry-date: expiry-date
      }
    )
    
    ;; Update counter
    (var-set next-benefit-id (+ benefit-id u1))
    
    (ok benefit-id)
  )
)

;; Redeem tokens for community benefit
(define-public (redeem-benefit (benefit-id uint))
  (let ((benefit-data (unwrap! (map-get? community-benefits { benefit-id: benefit-id }) ERR_BENEFIT_NOT_AVAILABLE))
        (user-balance (get-balance tx-sender))
        (redemption-id (var-get next-redemption-id))
        (confirmation-code (generate-confirmation-code tx-sender benefit-id)))
    
    ;; Validate redemption
    (asserts! (get is-active benefit-data) ERR_BENEFIT_NOT_AVAILABLE)
    (asserts! (> (get available-quantity benefit-data) u0) ERR_BENEFIT_NOT_AVAILABLE)
    (asserts! (> (get expiry-date benefit-data) stacks-block-height) ERR_BENEFIT_NOT_AVAILABLE)
    (asserts! (>= user-balance (get cost-tokens benefit-data)) ERR_INSUFFICIENT_TOKENS)
    
    ;; Deduct tokens
    (set-balance tx-sender (- user-balance (get cost-tokens benefit-data)))
    
    ;; Update benefit availability
    (map-set community-benefits
      { benefit-id: benefit-id }
      (merge benefit-data {
        available-quantity: (- (get available-quantity benefit-data) u1),
        total-redeemed: (+ (get total-redeemed benefit-data) u1)
      })
    )
    
    ;; Record redemption
    (map-set benefit-redemptions
      { redemption-id: redemption-id, user: tx-sender }
      {
        benefit-id: benefit-id,
        tokens-spent: (get cost-tokens benefit-data),
        redemption-date: stacks-block-height,
        status: u1,  ;; Pending
        confirmation-code: confirmation-code
      }
    )
    
    ;; Update statistics
    (var-set total-tokens-redeemed (+ (var-get total-tokens-redeemed) (get cost-tokens benefit-data)))
    (var-set next-redemption-id (+ redemption-id u1))
    
    ;; Update user redemption stats
    (let ((user-stats (default-to
                       { total-earned: u0, total-redeemed: u0, total-transfers-sent: u0, 
                         total-transfers-received: u0, first-reward-date: u0, reward-streak: u0 }
                       (map-get? user-rewards { user: tx-sender }))))
      (map-set user-rewards
        { user: tx-sender }
        (merge user-stats { total-redeemed: (+ (get total-redeemed user-stats) (get cost-tokens benefit-data)) })
      )
    )
    
    (ok { redemption-id: redemption-id, confirmation-code: confirmation-code })
  )
)

;; Admin function to adjust reward multiplier
(define-public (set-reward-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (and (>= new-multiplier u50) (<= new-multiplier u300)) ERR_INVALID_REWARD_RATE)
    (var-set reward-multiplier new-multiplier)
    (ok true)
  )
)

;; Admin function to add to community fund
(define-public (fund-community-treasury (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (mint-tokens tx-sender amount) ERR_TOKEN_TRANSFER_FAILED)
    (var-set community-fund (+ (var-get community-fund) amount))
    (ok true)
  )
)

;; Read-only Functions

;; Get token balance
(define-read-only (get-token-balance (owner principal))
  (ok (get-balance owner))
)

;; Get token information
(define-read-only (get-token-info)
  {
    name: (var-get token-name),
    symbol: (var-get token-symbol),
    decimals: (var-get token-decimals),
    total-supply: (var-get total-supply)
  }
)

;; Get reward claim details
(define-read-only (get-reward-claim (service-id uint))
  (map-get? reward-claims { service-id: service-id })
)

;; Get user reward statistics
(define-read-only (get-user-reward-stats (user principal))
  (map-get? user-rewards { user: user })
)

;; Get community benefit details
(define-read-only (get-community-benefit (benefit-id uint))
  (map-get? community-benefits { benefit-id: benefit-id })
)

;; Get benefit redemption details
(define-read-only (get-benefit-redemption (redemption-id uint) (user principal))
  (map-get? benefit-redemptions { redemption-id: redemption-id, user: user })
)

;; Get transfer details
(define-read-only (get-transfer-details (transfer-id uint))
  (map-get? transfer-history { transfer-id: transfer-id })
)

;; Get system token statistics
(define-read-only (get-token-stats)
  {
    total-supply: (var-get total-supply),
    total-rewards-distributed: (var-get total-rewards-distributed),
    total-tokens-redeemed: (var-get total-tokens-redeemed),
    community-fund: (var-get community-fund),
    reward-multiplier: (var-get reward-multiplier)
  }
)

;; Calculate potential reward for service
(define-read-only (calculate-potential-reward (service-type uint) (hours uint))
  (ok (calculate-service-reward service-type hours))
)

;; Get current reward rates
(define-read-only (get-reward-rates)
  {
    environmental: REWARD_ENVIRONMENTAL,
    community-support: REWARD_COMMUNITY_SUPPORT,
    infrastructure: REWARD_INFRASTRUCTURE,
    emergency-response: REWARD_EMERGENCY_RESPONSE,
    education: REWARD_EDUCATION,
    digital-services: REWARD_DIGITAL_SERVICES,
    multiplier: (var-get reward-multiplier)
  }
)

