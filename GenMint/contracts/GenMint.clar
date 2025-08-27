;; GenMint - Generative Art Platform Smart Contract
;; A platform for creating and minting algorithmically generated NFTs on Stacks

;; Note: This contract implements SIP-009 NFT standard functions
;; For production, you would typically use: (use-trait nft-trait .nft-trait)

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_ALREADY_MINTED (err u402))
(define-constant ERR_INVALID_TOKEN (err u403))
(define-constant ERR_INSUFFICIENT_FUNDS (err u404))
(define-constant ERR_ALGORITHM_NOT_FOUND (err u405))
(define-constant ERR_MAX_SUPPLY_REACHED (err u406))

;; Data Variables
(define-data-var next-token-id uint u1)
(define-data-var platform-fee uint u500) ;; 5% in basis points
(define-data-var max-supply uint u10000)

;; Data Maps
(define-map token-count principal uint)
(define-map token-uri uint (string-ascii 256))
(define-map token-algorithm uint (string-ascii 64))
(define-map token-seed uint uint)
(define-map token-creator uint principal)
(define-map token-royalty uint uint) ;; Royalty percentage in basis points

;; Algorithm registry
(define-map algorithms (string-ascii 64) {
    creator: principal,
    name: (string-ascii 64),
    description: (string-ascii 256),
    price: uint,
    active: bool
})

(define-map algorithm-usage (string-ascii 64) uint)

;; NFT Implementation
(define-non-fungible-token genmint-nft uint)

;; Get last token ID
(define-read-only (get-last-token-id)
    (ok (- (var-get next-token-id) u1))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
    (ok (map-get? token-uri token-id))
)

;; Get NFT owner
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? genmint-nft token-id))
)

;; Transfer NFT
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR_NOT_AUTHORIZED)
        (asserts! (is-some (nft-get-owner? genmint-nft token-id)) ERR_INVALID_TOKEN)
        (nft-transfer? genmint-nft token-id sender recipient)
    )
)

;; Register a new generative algorithm
(define-public (register-algorithm 
    (algorithm-id (string-ascii 64))
    (name (string-ascii 64))
    (description (string-ascii 256))
    (price uint))
    (let ((existing-algorithm (map-get? algorithms algorithm-id)))
        (asserts! (is-none existing-algorithm) ERR_ALREADY_MINTED)
        (ok (map-set algorithms algorithm-id {
            creator: tx-sender,
            name: name,
            description: description,
            price: price,
            active: true
        }))
    )
)

;; Get algorithm details
(define-read-only (get-algorithm (algorithm-id (string-ascii 64)))
    (map-get? algorithms algorithm-id)
)

;; Mint a new generative NFT
(define-public (mint-generative-nft 
    (algorithm-id (string-ascii 64))
    (seed uint)
    (uri (string-ascii 256))
    (royalty-percentage uint))
    (let (
        (token-id (var-get next-token-id))
        (algorithm-data (unwrap! (map-get? algorithms algorithm-id) ERR_ALGORITHM_NOT_FOUND))
        (algorithm-price (get price algorithm-data))
        (algorithm-creator (get creator algorithm-data))
        (platform-fee-amount (/ (* algorithm-price (var-get platform-fee)) u10000))
        (creator-payment (- algorithm-price platform-fee-amount))
    )
        ;; Check if max supply reached
        (asserts! (< token-id (var-get max-supply)) ERR_MAX_SUPPLY_REACHED)
        
        ;; Check if algorithm is active
        (asserts! (get active algorithm-data) ERR_ALGORITHM_NOT_FOUND)
        
        ;; Check if royalty percentage is valid (max 10%)
        (asserts! (<= royalty-percentage u1000) ERR_NOT_AUTHORIZED)
        
        ;; Transfer payment to algorithm creator and platform
        (if (> algorithm-price u0)
            (begin
                (try! (stx-transfer? creator-payment tx-sender algorithm-creator))
                (try! (stx-transfer? platform-fee-amount tx-sender CONTRACT_OWNER))
            )
            true
        )
        
        ;; Mint the NFT
        (try! (nft-mint? genmint-nft token-id tx-sender))
        
        ;; Store token metadata
        (map-set token-uri token-id uri)
        (map-set token-algorithm token-id algorithm-id)
        (map-set token-seed token-id seed)
        (map-set token-creator token-id tx-sender)
        (map-set token-royalty token-id royalty-percentage)
        
        ;; Update counters
        (var-set next-token-id (+ token-id u1))
        (map-set algorithm-usage algorithm-id 
            (+ (default-to u0 (map-get? algorithm-usage algorithm-id)) u1))
        (map-set token-count tx-sender 
            (+ (default-to u0 (map-get? token-count tx-sender)) u1))
        
        (ok token-id)
    )
)

;; Get token metadata
(define-read-only (get-token-metadata (token-id uint))
    (let (
        (algorithm-id (map-get? token-algorithm token-id))
        (seed (map-get? token-seed token-id))
        (creator (map-get? token-creator token-id))
        (royalty (map-get? token-royalty token-id))
    )
        (ok {
            algorithm: algorithm-id,
            seed: seed,
            creator: creator,
            royalty: royalty
        })
    )
)

;; Get user's token count
(define-read-only (get-user-token-count (user principal))
    (default-to u0 (map-get? token-count user))
)

;; Get algorithm usage stats
(define-read-only (get-algorithm-usage (algorithm-id (string-ascii 64)))
    (default-to u0 (map-get? algorithm-usage algorithm-id))
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (<= new-fee u2000) ERR_NOT_AUTHORIZED) ;; Max 20%
        (ok (var-set platform-fee new-fee))
    )
)

;; Admin function to toggle algorithm status
(define-public (toggle-algorithm-status (algorithm-id (string-ascii 64)))
    (let ((algorithm-data (unwrap! (map-get? algorithms algorithm-id) ERR_ALGORITHM_NOT_FOUND)))
        (asserts! (or 
            (is-eq tx-sender CONTRACT_OWNER) 
            (is-eq tx-sender (get creator algorithm-data))
        ) ERR_NOT_AUTHORIZED)
        (ok (map-set algorithms algorithm-id 
            (merge algorithm-data { active: (not (get active algorithm-data)) })
        ))
    )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    (ok {
        total-minted: (- (var-get next-token-id) u1),
        max-supply: (var-get max-supply),
        platform-fee: (var-get platform-fee)
    })
)