;; Digital Savings Circles (Chama/Tontine) Contract
;; Enables rotating savings and credit associations on Stacks

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u300))
(define-constant ERR_INVALID_AMOUNT (err u301))
(define-constant ERR_GROUP_NOT_FOUND (err u302))
(define-constant ERR_ALREADY_MEMBER (err u303))
(define-constant ERR_GROUP_FULL (err u304))
(define-constant ERR_PAYMENT_OVERDUE (err u305))
(define-constant ERR_NOT_PAYOUT_TIME (err u306))

(define-data-var group-counter uint u0)

(define-map savings-groups uint {
    creator: principal,
    name: (string-ascii 50),
    contribution-amount: uint,
    max-members: uint,
    current-members: uint,
    payout-frequency: uint,
    next-payout: uint,
    current-recipient: uint,
    total-pool: uint,
    status: (string-ascii 20)
})

(define-map group-members { group-id: uint, member: principal } {
    position: uint,
    contributions-made: uint,
    last-contribution: uint,
    has-received-payout: bool
})

(define-map member-groups principal (list 50 uint))

;; Create savings group
(define-public (create-group (name (string-ascii 50)) (contribution-amount uint) 
                            (max-members uint) (payout-frequency uint))
    (let ((group-id (+ (var-get group-counter) u1)))
        (asserts! (> contribution-amount u0) ERR_INVALID_AMOUNT)
        (asserts! (and (> max-members u1) (<= max-members u20)) ERR_INVALID_AMOUNT)
        (map-set savings-groups group-id {
            creator: tx-sender,
            name: name,
            contribution-amount: contribution-amount,
            max-members: max-members,
            current-members: u1,
            payout-frequency: payout-frequency,
            next-payout: (+ stacks-block-height payout-frequency),
            current-recipient: u0,
            total-pool: u0,
            status: "forming"
        })
        (map-set group-members { group-id: group-id, member: tx-sender } {
            position: u1,
            contributions-made: u0,
            last-contribution: u0,
            has-received-payout: false
        })
        (var-set group-counter group-id)
        (ok group-id)
    )
)

;; Join savings group
(define-public (join-group (group-id uint))
    (let ((group (unwrap! (map-get? savings-groups group-id) ERR_GROUP_NOT_FOUND))
          (new-member-count (+ (get current-members group) u1)))
        (asserts! (is-none (map-get? group-members { group-id: group-id, member: tx-sender })) ERR_ALREADY_MEMBER)
        (asserts! (<= new-member-count (get max-members group)) ERR_GROUP_FULL)
        (map-set group-members { group-id: group-id, member: tx-sender } {
            position: new-member-count,
            contributions-made: u0,
            last-contribution: u0,
            has-received-payout: false
        })
        (map-set savings-groups group-id (merge group { 
            current-members: new-member-count,
            status: (if (is-eq new-member-count (get max-members group)) "active" "forming")
        }))
        (ok true)
    )
)

;; Make contribution
(define-public (contribute (group-id uint))
    (let ((group (unwrap! (map-get? savings-groups group-id) ERR_GROUP_NOT_FOUND))
          (member (unwrap! (map-get? group-members { group-id: group-id, member: tx-sender }) ERR_NOT_AUTHORIZED)))
        (asserts! (is-eq (get status group) "active") ERR_NOT_AUTHORIZED)
        (try! (stx-transfer? (get contribution-amount group) tx-sender (as-contract tx-sender)))
        (map-set group-members { group-id: group-id, member: tx-sender } 
                (merge member {
                    contributions-made: (+ (get contributions-made member) u1),
                    last-contribution: stacks-block-height
                }))
        (map-set savings-groups group-id 
                (merge group {
                    total-pool: (+ (get total-pool group) (get contribution-amount group))
                }))
        (ok true)
    )
)

;; Process payout to next member
(define-public (process-payout (group-id uint))
    (let ((group (unwrap! (map-get? savings-groups group-id) ERR_GROUP_NOT_FOUND))
          (next-recipient (+ (get current-recipient group) u1)))
        (asserts! (is-eq (get status group) "active") ERR_NOT_AUTHORIZED)
        (asserts! (>= stacks-block-height (get next-payout group)) ERR_NOT_PAYOUT_TIME)
        (asserts! (>= (get total-pool group) (get contribution-amount group)) ERR_INVALID_AMOUNT)
        
        ;; Find next recipient (simplified - in practice would iterate through members)
        (let ((payout-amount (* (get contribution-amount group) (get max-members group))))
            (try! (as-contract (stx-transfer? payout-amount tx-sender tx-sender))) ;; Placeholder for actual recipient
            (map-set savings-groups group-id (merge group {
                current-recipient: next-recipient,
                next-payout: (+ stacks-block-height (get payout-frequency group)),
                total-pool: (- (get total-pool group) payout-amount)
            }))
            (ok payout-amount)
        )
    )
)

;; Read-only functions
(define-read-only (get-group (group-id uint))
    (map-get? savings-groups group-id)
)

(define-read-only (get-member-info (group-id uint) (member principal))
    (map-get? group-members { group-id: group-id, member: member })
)

(define-read-only (get-total-groups)
    (var-get group-counter)
)