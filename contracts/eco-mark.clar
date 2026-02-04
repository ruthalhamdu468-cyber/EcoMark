;; EcoMark - Decentralized Eco-Labelling Smart Contract
;; This contract manages the certification of sustainable goods through authorized certifiers

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-EXPIRED (err u104))
(define-constant ERR-NOT-CERTIFIER (err u105))
(define-constant ERR-INVALID-SCORE (err u106))
(define-constant ERR-PRODUCT-NOT-FOUND (err u107))
(define-constant ERR-CERTIFICATION-EXISTS (err u108))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-SUSTAINABILITY-SCORE u10)
(define-constant MIN-SUSTAINABILITY-SCORE u1)
(define-constant CERTIFICATION-DURATION u52560) ;; ~1 year in blocks

;; Data variables
(define-data-var admin principal CONTRACT-OWNER)
(define-data-var next-product-id uint u1)
(define-data-var total-products uint u0)
(define-data-var total-certifications uint u0)

;; Data maps
(define-map authorized-certifiers principal bool)
(define-map products
    { product-id: uint }
    {
        name: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        company: (string-ascii 100),
        registrar: principal,
        registered-at: uint
    }
)

(define-map certifications
    { product-id: uint }
    {
        certification-level: (string-ascii 20),
        sustainability-score: uint,
        certifier: principal,
        issued-at: uint,
        expires-at: uint,
        is-active: bool,
        certification-hash: (string-ascii 64)
    }
)

(define-map certification-history
    { product-id: uint, certification-id: uint }
    {
        action: (string-ascii 20),
        certifier: principal,
        timestamp: uint,
        previous-score: uint,
        new-score: uint
    }
)

;; Private helper functions
(define-private (is-admin (caller principal))
    (is-eq caller (var-get admin))
)

(define-private (is-authorized-certifier (caller principal))
    (default-to false (map-get? authorized-certifiers caller))
)

(define-private (get-certification-level (score uint))
    (if (<= score u3)
        "Bronze"
        (if (<= score u6)
            "Silver"
            (if (<= score u8)
                "Gold"
                "Platinum"
            )
        )
    )
)

(define-private (is-certification-valid (product-id uint))
    (match (map-get? certifications { product-id: product-id })
        cert (and (get is-active cert) (> (get expires-at cert) stacks-block-height))
        false
    )
)

(define-private (generate-certification-hash (product-id uint) (score uint) (timestamp uint))
    (let
        (
            (base-string "eco-cert")
            (combined-data (+ (+ product-id score) timestamp))
        )
        (if (<= combined-data u100)
            "eco-cert-low"
            (if (<= combined-data u1000)
                "eco-cert-medium"
                "eco-cert-high"
            )
        )
    )
)

;; Administrative functions
(define-public (set-admin (new-admin principal))
    (begin
        (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
        (var-set admin new-admin)
        (ok true)
    )
)

(define-public (add-certifier (certifier principal))
    (begin
        (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
        (map-set authorized-certifiers certifier true)
        (ok true)
    )
)

(define-public (remove-certifier (certifier principal))
    (begin
        (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED)
        (map-delete authorized-certifiers certifier)
        (ok true)
    )
)

;; Product registration functions
(define-public (register-product 
    (name (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50))
    (company (string-ascii 100))
    )
    (let
        (
            (product-id (var-get next-product-id))
        )
        (asserts! (is-authorized-certifier tx-sender) ERR-NOT-CERTIFIER)
        (asserts! (> (len name) u0) ERR-INVALID-INPUT)
        (asserts! (> (len company) u0) ERR-INVALID-INPUT)
        
        (map-set products
            { product-id: product-id }
            {
                name: name,
                description: description,
                category: category,
                company: company,
                registrar: tx-sender,
                registered-at: stacks-block-height
            }
        )
        
        (var-set next-product-id (+ product-id u1))
        (var-set total-products (+ (var-get total-products) u1))
        (ok product-id)
    )
)

;; Certification functions
(define-public (issue-certification 
    (product-id uint)
    (sustainability-score uint)
    )
    (let
        (
            (certification-level (get-certification-level sustainability-score))
            (expires-at (+ stacks-block-height CERTIFICATION-DURATION))
            (cert-hash (generate-certification-hash product-id sustainability-score stacks-block-height))
        )
        (asserts! (is-authorized-certifier tx-sender) ERR-NOT-CERTIFIER)
        (asserts! (is-some (map-get? products { product-id: product-id })) ERR-PRODUCT-NOT-FOUND)
        (asserts! (and (>= sustainability-score MIN-SUSTAINABILITY-SCORE) 
                      (<= sustainability-score MAX-SUSTAINABILITY-SCORE)) ERR-INVALID-SCORE)
        (asserts! (is-none (map-get? certifications { product-id: product-id })) ERR-CERTIFICATION-EXISTS)
        
        (map-set certifications
            { product-id: product-id }
            {
                certification-level: certification-level,
                sustainability-score: sustainability-score,
                certifier: tx-sender,
                issued-at: stacks-block-height,
                expires-at: expires-at,
                is-active: true,
                certification-hash: cert-hash
            }
        )
        
        (map-set certification-history
            { product-id: product-id, certification-id: (var-get total-certifications) }
            {
                action: "issued",
                certifier: tx-sender,
                timestamp: stacks-block-height,
                previous-score: u0,
                new-score: sustainability-score
            }
        )
        
        (var-set total-certifications (+ (var-get total-certifications) u1))
        (ok true)
    )
)

(define-public (renew-certification 
    (product-id uint)
    (new-sustainability-score uint)
    )
    (let
        (
            (existing-cert (unwrap! (map-get? certifications { product-id: product-id }) ERR-NOT-FOUND))
            (new-level (get-certification-level new-sustainability-score))
            (new-expires-at (+ stacks-block-height CERTIFICATION-DURATION))
            (new-hash (generate-certification-hash product-id new-sustainability-score stacks-block-height))
        )
        (asserts! (is-authorized-certifier tx-sender) ERR-NOT-CERTIFIER)
        (asserts! (and (>= new-sustainability-score MIN-SUSTAINABILITY-SCORE) 
                      (<= new-sustainability-score MAX-SUSTAINABILITY-SCORE)) ERR-INVALID-SCORE)
        
        (map-set certifications
            { product-id: product-id }
            (merge existing-cert {
                certification-level: new-level,
                sustainability-score: new-sustainability-score,
                certifier: tx-sender,
                issued-at: stacks-block-height,
                expires-at: new-expires-at,
                is-active: true,
                certification-hash: new-hash
            })
        )
        
        (map-set certification-history
            { product-id: product-id, certification-id: (var-get total-certifications) }
            {
                action: "renewed",
                certifier: tx-sender,
                timestamp: stacks-block-height,
                previous-score: (get sustainability-score existing-cert),
                new-score: new-sustainability-score
            }
        )
        
        (var-set total-certifications (+ (var-get total-certifications) u1))
        (ok true)
    )
)

(define-public (revoke-certification (product-id uint))
    (let
        (
            (existing-cert (unwrap! (map-get? certifications { product-id: product-id }) ERR-NOT-FOUND))
        )
        (asserts! (is-authorized-certifier tx-sender) ERR-NOT-CERTIFIER)
        
        (map-set certifications
            { product-id: product-id }
            (merge existing-cert { is-active: false })
        )
        
        (map-set certification-history
            { product-id: product-id, certification-id: (var-get total-certifications) }
            {
                action: "revoked",
                certifier: tx-sender,
                timestamp: stacks-block-height,
                previous-score: (get sustainability-score existing-cert),
                new-score: u0
            }
        )
        
        (var-set total-certifications (+ (var-get total-certifications) u1))
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-admin)
    (var-get admin)
)

(define-read-only (is-certifier (principal-to-check principal))
    (is-authorized-certifier principal-to-check)
)

(define-read-only (get-product-info (product-id uint))
    (map-get? products { product-id: product-id })
)

(define-read-only (get-certification (product-id uint))
    (map-get? certifications { product-id: product-id })
)

(define-read-only (verify-certification (product-id uint))
    (match (map-get? certifications { product-id: product-id })
        cert {
            is-valid: (and (get is-active cert) (> (get expires-at cert) stacks-block-height)),
            level: (get certification-level cert),
            score: (get sustainability-score cert),
            expires-at: (get expires-at cert),
            certifier: (get certifier cert)
        }
        { is-valid: false, level: "", score: u0, expires-at: u0, certifier: CONTRACT-OWNER }
    )
)

(define-read-only (get-certification-history (product-id uint) (certification-id uint))
    (map-get? certification-history { product-id: product-id, certification-id: certification-id })
)

(define-read-only (get-total-products)
    (var-get total-products)
)

(define-read-only (get-total-certifications)
    (var-get total-certifications)
)

(define-read-only (get-next-product-id)
    (var-get next-product-id)
)

