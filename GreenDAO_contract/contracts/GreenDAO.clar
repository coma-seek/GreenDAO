;; title: GreenDAO
;; version: 1.0.0
;; summary: Sustainability program governance with policy adoption framework
;; description: A DAO smart contract for managing sustainability policies through
;;              democratic governance, allowing members to propose, vote on, and
;;              adopt environmental and sustainability initiatives.

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_MEMBER (err u101))
(define-constant ERR_ALREADY_MEMBER (err u102))
(define-constant ERR_POLICY_NOT_FOUND (err u103))
(define-constant ERR_POLICY_EXPIRED (err u104))
(define-constant ERR_POLICY_ALREADY_EXECUTED (err u105))
(define-constant ERR_ALREADY_VOTED (err u106))
(define-constant ERR_INVALID_VOTE (err u107))
(define-constant ERR_VOTING_PERIOD_ACTIVE (err u108))
(define-constant ERR_QUORUM_NOT_REACHED (err u109))
(define-constant ERR_INSUFFICIENT_VOTES (err u110))

;; Voting and policy parameters
(define-constant VOTING_PERIOD u1440) ;; ~10 days in blocks (assuming 10 min/block)
(define-constant QUORUM_PERCENTAGE u30) ;; 30% of members must vote
(define-constant APPROVAL_THRESHOLD u66) ;; 66% approval needed

;; data vars
(define-data-var policy-nonce uint u0)
(define-data-var total-members uint u1) ;; Start with 1 (contract owner)

;; data maps
;; Member management
(define-map members principal bool)

;; Policy proposals
(define-map policies
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        start-block: uint,
        end-block: uint,
        yes-votes: uint,
        no-votes: uint,
        executed: bool,
        passed: bool
    }
)

;; Track votes by policy and voter
(define-map votes
    {policy-id: uint, voter: principal}
    {vote: bool} ;; true = yes, false = no
)

;; Track adopted policies
(define-map adopted-policies uint bool)

;; Initialize contract owner as first member
(map-set members CONTRACT_OWNER true)

;; private functions

;; Calculate if quorum is reached
(define-private (check-quorum (yes-votes uint) (no-votes uint))
    (let
        (
            (total-votes (+ yes-votes no-votes))
            (members-count (var-get total-members))
            (required-votes (/ (* members-count QUORUM_PERCENTAGE) u100))
        )
        (>= total-votes required-votes)
    )
)

;; Calculate if approval threshold is met
(define-private (check-approval (yes-votes uint) (no-votes uint))
    (let
        (
            (total-votes (+ yes-votes no-votes))
            (approval-votes (/ (* total-votes APPROVAL_THRESHOLD) u100))
        )
        (>= yes-votes approval-votes)
    )
)

;; public functions

;; Member management functions

;; Add a new member to the DAO (only owner can add)
(define-public (add-member (new-member principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-none (map-get? members new-member)) ERR_ALREADY_MEMBER)
        (map-set members new-member true)
        (var-set total-members (+ (var-get total-members) u1))
        (ok true)
    )
)

;; Remove a member from the DAO (only owner can remove)
(define-public (remove-member (member principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (not (is-eq member CONTRACT_OWNER)) ERR_UNAUTHORIZED) ;; Cannot remove owner
        (asserts! (is-some (map-get? members member)) ERR_NOT_MEMBER)
        (map-delete members member)
        (var-set total-members (- (var-get total-members) u1))
        (ok true)
    )
)

;; Policy proposal functions

;; Create a new policy proposal
(define-public (create-policy
    (title (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50)))
    (let
        (
            (policy-id (var-get policy-nonce))
            (current-block stacks-block-height)
        )
        (asserts! (is-some (map-get? members tx-sender)) ERR_NOT_MEMBER)

        (map-set policies policy-id
            {
                proposer: tx-sender,
                title: title,
                description: description,
                category: category,
                start-block: current-block,
                end-block: (+ current-block VOTING_PERIOD),
                yes-votes: u0,
                no-votes: u0,
                executed: false,
                passed: false
            }
        )

        (var-set policy-nonce (+ policy-id u1))
        (ok policy-id)
    )
)

;; Vote on a policy proposal
(define-public (vote-on-policy (policy-id uint) (vote-yes bool))
    (let
        (
            (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
            (current-block stacks-block-height)
        )
        ;; Verify voter is a member
        (asserts! (is-some (map-get? members tx-sender)) ERR_NOT_MEMBER)

        ;; Verify voting period is active
        (asserts! (< current-block (get end-block policy)) ERR_POLICY_EXPIRED)

        ;; Verify hasn't already voted
        (asserts! (is-none (map-get? votes {policy-id: policy-id, voter: tx-sender})) ERR_ALREADY_VOTED)

        ;; Record the vote
        (map-set votes {policy-id: policy-id, voter: tx-sender} {vote: vote-yes})

        ;; Update vote counts
        (if vote-yes
            (map-set policies policy-id (merge policy {yes-votes: (+ (get yes-votes policy) u1)}))
            (map-set policies policy-id (merge policy {no-votes: (+ (get no-votes policy) u1)}))
        )

        (ok true)
    )
)

;; Execute/finalize a policy after voting period
(define-public (execute-policy (policy-id uint))
    (let
        (
            (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
            (current-block stacks-block-height)
            (yes-votes (get yes-votes policy))
            (no-votes (get no-votes policy))
        )
        ;; Verify voting period has ended
        (asserts! (>= current-block (get end-block policy)) ERR_VOTING_PERIOD_ACTIVE)

        ;; Verify not already executed
        (asserts! (not (get executed policy)) ERR_POLICY_ALREADY_EXECUTED)

        ;; Check quorum
        (asserts! (check-quorum yes-votes no-votes) ERR_QUORUM_NOT_REACHED)

        ;; Check if passed
        (let
            (
                (passed (check-approval yes-votes no-votes))
            )
            ;; Mark as executed
            (map-set policies policy-id (merge policy {executed: true, passed: passed}))

            ;; If passed, add to adopted policies
            (if passed
                (map-set adopted-policies policy-id true)
                false
            )

            (ok passed)
        )
    )
)

;; read only functions

;; Check if an address is a member
(define-read-only (is-member (address principal))
    (ok (is-some (map-get? members address)))
)

;; Get total member count
(define-read-only (get-member-count)
    (ok (var-get total-members))
)

;; Get policy details
(define-read-only (get-policy (policy-id uint))
    (ok (map-get? policies policy-id))
)

;; Get vote for a specific voter on a policy
(define-read-only (get-vote (policy-id uint) (voter principal))
    (ok (map-get? votes {policy-id: policy-id, voter: voter}))
)

;; Check if a policy was adopted
(define-read-only (is-policy-adopted (policy-id uint))
    (ok (default-to false (map-get? adopted-policies policy-id)))
)

;; Get current policy nonce (total proposals created)
(define-read-only (get-policy-count)
    (ok (var-get policy-nonce))
)

;; Get policy status (active, ended, or executed)
(define-read-only (get-policy-status (policy-id uint))
    (let
        (
            (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
            (current-block stacks-block-height)
        )
        (ok
            (if (get executed policy)
                "executed"
                (if (< current-block (get end-block policy))
                    "active"
                    "ended"
                )
            )
        )
    )
)

;; Get voting results for a policy
(define-read-only (get-voting-results (policy-id uint))
    (let
        (
            (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
            (yes-votes (get yes-votes policy))
            (no-votes (get no-votes policy))
            (total-votes (+ yes-votes no-votes))
        )
        (ok {
            yes-votes: yes-votes,
            no-votes: no-votes,
            total-votes: total-votes,
            quorum-reached: (check-quorum yes-votes no-votes),
            approval-met: (check-approval yes-votes no-votes)
        })
    )
)
