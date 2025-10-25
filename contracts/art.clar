;; ArtVault - Digital Art Provenance and Trading Platform

;; Error Constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_ADMIN (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_NOT_FOUND (err u103))
(define-constant ERR_INSUFFICIENT_BALANCE (err u104))
(define-constant ERR_ARTWORK_UNAVAILABLE (err u105))
(define-constant ERR_INVALID_PARAMS (err u106))
(define-constant ERR_SYSTEM_LOCKED (err u107))
(define-constant ERR_LIMIT_REACHED (err u108))

(define-constant ADMIN tx-sender)
(define-constant COMMISSION_RATE u250) ;; 2.5%
(define-constant MAX_PIECES_PER_ARTIST u500)

;; State Variables
(define-data-var treasury-funds uint u0)
(define-data-var artwork-counter uint u0)
(define-data-var sale-counter uint u0)
(define-data-var system-active bool true)

;; Data Maps
(define-map artists principal
    {
        authenticated: bool,
        portfolio-size: uint,
        reputation: uint,
        status: bool,
        joined-at: uint,
        last-seen: uint,
        total-revenue: uint
    }
)

(define-map appraisers principal
    {
        certified: bool,
        active-appraisal: uint,
        expertise: (string-ascii 64),
        rate: uint,
        appraisals-done: uint,
        rating: uint
    }
)

(define-map artworks uint
    {
        creator: principal,
        medium: (string-ascii 64),
        asking-price: uint,
        dimensions: (string-ascii 128),
        on-market: bool,
        appraisal-count: uint,
        minted-at: uint,
        year-created: uint,
        description: (string-ascii 256),
        provenance: (string-ascii 256)
    }
)

(define-map transactions uint
    {
        collector: principal,
        amount-paid: uint,
        status: (string-ascii 20),
        timestamp: uint,
        certificate-hash: (string-ascii 128),
        previous-owner: (optional principal)
    }
)

;; Helper Functions
(define-private (is-admin)
    (is-eq tx-sender ADMIN)
)

(define-private (check-price (price uint))
    (> price u500)
)

(define-private (check-dimensions (dims (string-ascii 128)))
    (let ((length (len dims)))
        (and (> length u0) (<= length u128))
    )
)

(define-private (calculate-commission (amount uint))
    (/ (* amount COMMISSION_RATE) u10000)
)

;; Read Functions
(define-read-only (fetch-artist (addr principal))
    (map-get? artists addr)
)

(define-read-only (fetch-artwork (id uint))
    (map-get? artworks id)
)

(define-read-only (fetch-transaction (id uint))
    (map-get? transactions id)
)

(define-read-only (treasury-balance)
    (var-get treasury-funds)
)

;; Public Functions
(define-public (onboard-artist)
    (let ((existing (map-get? artists tx-sender)))
    (asserts! (var-get system-active) ERR_SYSTEM_LOCKED)
    (asserts! (is-none existing) ERR_ALREADY_EXISTS)
    (map-set artists tx-sender
        {
            authenticated: true,
            portfolio-size: u0,
            reputation: u100,
            status: true,
            joined-at: block-height,
            last-seen: block-height,
            total-revenue: u0
        }
    )
    (ok true))
)

(define-public (onboard-appraiser (expertise (string-ascii 64)))
    (let ((existing (map-get? appraisers tx-sender)))
    (asserts! (var-get system-active) ERR_SYSTEM_LOCKED)
    (asserts! (is-none existing) ERR_ALREADY_EXISTS)
    (map-set appraisers tx-sender
        {
            certified: true,
            active-appraisal: u0,
            expertise: expertise,
            rate: u0,
            appraisals-done: u0,
            rating: u300
        }
    )
    (ok true))
)

(define-public (mint-artwork 
    (medium (string-ascii 64))
    (asking-price uint)
    (dimensions (string-ascii 128))
    (year-created uint)
    (description (string-ascii 256))
    (provenance (string-ascii 256))
)
    (let (
        (profile (unwrap! (map-get? artists tx-sender) ERR_NOT_FOUND))
        (artwork-id (var-get artwork-counter))
    )
    (asserts! (var-get system-active) ERR_SYSTEM_LOCKED)
    (asserts! (get authenticated profile) ERR_UNAUTHORIZED)
    (asserts! (< (get portfolio-size profile) MAX_PIECES_PER_ARTIST) ERR_LIMIT_REACHED)
    (asserts! (check-price asking-price) ERR_INVALID_PARAMS)
    (asserts! (check-dimensions dimensions) ERR_INVALID_PARAMS)
    
    (map-set artworks artwork-id
        {
            creator: tx-sender,
            medium: medium,
            asking-price: asking-price,
            dimensions: dimensions,
            on-market: true,
            appraisal-count: u0,
            minted-at: block-height,
            year-created: year-created,
            description: description,
            provenance: provenance
        }
    )
    
    (map-set artists tx-sender
        (merge profile { 
            portfolio-size: (+ (get portfolio-size profile) u1),
            last-seen: block-height
        })
    )
    
    (var-set artwork-counter (+ artwork-id u1))
    (ok artwork-id))
)

(define-public (toggle-system (new-state bool))
    (begin
        (asserts! (is-admin) ERR_NOT_ADMIN)
        (var-set system-active new-state)
        (ok true)
    )
)