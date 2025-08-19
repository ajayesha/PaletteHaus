;; PaletteHaus
;; A decentralized artistic project funding platform with exhibition-based milestone releases

;; Constants
(define-constant CURATOR_CHIEF tx-sender)
(define-constant MINIMUM_PATRON_PLEDGE u200)
(define-constant EXHIBITION_WINDOW u672) ;; ~7 days in blocks
(define-constant PATRON_APPROVAL u550) ;; 55.0% represented as 550/1000
(define-constant MAX_PROJECT_BUDGET u600000000)
(define-constant MIN_CONCEPT_LENGTH u8)
(define-constant MIN_STATEMENT_LENGTH u20)

;; Error codes
(define-constant ERR_CURATOR_ONLY (err u400))
(define-constant ERR_INVALID_PROJECT (err u401))
(define-constant ERR_DUPLICATE_PATRONAGE (err u402))
(define-constant ERR_INSUFFICIENT_PLEDGE (err u403))
(define-constant ERR_EXHIBITION_CLOSED (err u404))
(define-constant ERR_SHOWCASE_INVALID (err u405))
(define-constant ERR_PROJECT_NOT_COMMISSIONED (err u406))
(define-constant ERR_INVALID_BUDGET (err u407))
(define-constant ERR_INVALID_SHOWCASE_COUNT (err u408))
(define-constant ERR_INVALID_CONCEPT (err u409))
(define-constant ERR_INVALID_STATEMENT (err u410))

;; Data Maps and Variables
(define-map ArtisticProjects
    { project-id: uint }
    {
        artist: principal,
        concept-title: (string-ascii 100),
        artistic-statement: (string-ascii 500),
        total-budget: uint,
        showcase-count: uint,
        current-showcase: uint,
        proposal-block: uint,
        exhibition-close: uint,
        status: (string-ascii 20),
        total-patronage: uint,
        total-criticism: uint,
        total-patron-influence: uint
    }
)

(define-map ArtShowcases
    { project-id: uint, showcase-id: uint }
    {
        budget-allocation: uint,
        showcase-vision: (string-ascii 200),
        status: (string-ascii 20),
        artwork-documentation: (optional (string-ascii 200))
    }
)

(define-map PatronSupport
    { project-id: uint, patron: principal }
    {
        pledge-amount: uint,
        supports-project: bool,
        invested-amount: uint
    }
)

(define-map PatronInvestments
    { patron: principal }
    { total-invested: uint }
)

(define-data-var project-counter uint u0)

;; Helper function to get current block height
(define-private (get-current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-curator-chief)
    (is-eq tx-sender CURATOR_CHIEF)
)

(define-private (calculate-patron-influence (pledge-amount uint))
    pledge-amount
)

(define-private (is-valid-project-id (project-id uint))
    (and (> project-id u0) (<= project-id (var-get project-counter)))
)

(define-private (is-valid-showcase-id (showcase-id uint) (showcase-count uint))
    (< showcase-id showcase-count)
)

(define-private (is-valid-budget (amount uint))
    (and (> amount u0) (<= amount MAX_PROJECT_BUDGET))
)

(define-private (is-valid-concept (concept (string-ascii 100)))
    (>= (len concept) MIN_CONCEPT_LENGTH)
)

(define-private (is-valid-statement (statement (string-ascii 500)))
    (>= (len statement) MIN_STATEMENT_LENGTH)
)

(define-private (validate-and-process-patronage (support-choice bool) (patron-influence uint) (project-data (tuple (total-patronage uint) (total-criticism uint) (total-patron-influence uint))))
    (let (
        (safe-support (validate-support-choice support-choice))
        (current-patronage (get total-patronage project-data))
        (current-criticism (get total-criticism project-data))
        (current-total-influence (get total-patron-influence project-data))
    )
        {
            total-patronage: (if safe-support 
                (+ current-patronage patron-influence)
                current-patronage
            ),
            total-criticism: (if safe-support
                current-criticism
                (+ current-criticism patron-influence)
            ),
            total-patron-influence: (+ current-total-influence patron-influence)
        }
    )
)

(define-private (validate-support-choice (support-choice bool))
    (if support-choice true false)
)

(define-private (safe-merge-project-patronage (project-map {
        artist: principal,
        concept-title: (string-ascii 100),
        artistic-statement: (string-ascii 500),
        total-budget: uint,
        showcase-count: uint,
        current-showcase: uint,
        proposal-block: uint,
        exhibition-close: uint,
        status: (string-ascii 20),
        total-patronage: uint,
        total-criticism: uint,
        total-patron-influence: uint
    }) 
    (patronage-updates {
        total-patronage: uint,
        total-criticism: uint,
        total-patron-influence: uint
    }))
    (merge project-map
        {
            total-patronage: (get total-patronage patronage-updates),
            total-criticism: (get total-criticism patronage-updates),
            total-patron-influence: (get total-patron-influence patronage-updates)
        }
    )
)

;; Public functions
(define-public (propose-artistic-project (concept-title (string-ascii 100)) 
                                        (artistic-statement (string-ascii 500)) 
                                        (total-budget uint)
                                        (showcase-count uint))
    (begin
        (asserts! (is-valid-concept concept-title) ERR_INVALID_CONCEPT)
        (asserts! (is-valid-statement artistic-statement) ERR_INVALID_STATEMENT)
        (asserts! (is-valid-budget total-budget) ERR_INVALID_BUDGET)
        (asserts! (and (> showcase-count u0) (<= showcase-count u5)) ERR_INVALID_SHOWCASE_COUNT)
        
        (let ((project-id (+ (var-get project-counter) u1))
              (current-height (get-current-block-height)))
            (map-set ArtisticProjects
                { project-id: project-id }
                {
                    artist: tx-sender,
                    concept-title: concept-title,
                    artistic-statement: artistic-statement,
                    total-budget: total-budget,
                    showcase-count: showcase-count,
                    current-showcase: u0,
                    proposal-block: current-height,
                    exhibition-close: (+ current-height EXHIBITION_WINDOW),
                    status: "EXHIBITION",
                    total-patronage: u0,
                    total-criticism: u0,
                    total-patron-influence: u0
                }
            )
            (var-set project-counter project-id)
            (ok project-id)
        )
    )
)

(define-public (design-art-showcase (project-id uint) 
                                   (showcase-id uint)
                                   (budget-allocation uint)
                                   (showcase-vision (string-ascii 200)))
    (begin
        (asserts! (>= (len showcase-vision) MIN_STATEMENT_LENGTH) ERR_INVALID_STATEMENT)
        (let ((project (unwrap! (map-get? ArtisticProjects {project-id: project-id}) ERR_INVALID_PROJECT)))
            (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
            (asserts! (is-valid-budget budget-allocation) ERR_INVALID_BUDGET)
            (asserts! (is-valid-showcase-id showcase-id (get showcase-count project)) ERR_SHOWCASE_INVALID)
            (asserts! (is-eq (get artist project) tx-sender) ERR_CURATOR_ONLY)
            
            (map-set ArtShowcases
                { project-id: project-id, showcase-id: showcase-id }
                {
                    budget-allocation: budget-allocation,
                    showcase-vision: showcase-vision,
                    status: "PREPARING",
                    artwork-documentation: none
                }
            )
            (ok true)
        )
    )
)

(define-public (provide-patron-support (project-id uint) (support-project bool) (pledge-amount uint))
    (let (
        (project (unwrap! (map-get? ArtisticProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (current-block (get-current-block-height))
        (patron-influence (calculate-patron-influence pledge-amount))
        (safe-support (validate-support-choice support-project))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (>= pledge-amount MINIMUM_PATRON_PLEDGE) ERR_INSUFFICIENT_PLEDGE)
        (asserts! (<= current-block (get exhibition-close project)) ERR_EXHIBITION_CLOSED)
        (asserts! (is-none (map-get? PatronSupport {project-id: project-id, patron: tx-sender})) ERR_DUPLICATE_PATRONAGE)
        
        (try! (stx-transfer? pledge-amount tx-sender (as-contract tx-sender)))
        
        (map-set PatronSupport
            {project-id: project-id, patron: tx-sender}
            {
                pledge-amount: pledge-amount,
                supports-project: safe-support,
                invested-amount: pledge-amount
            }
        )
        
        (let (
            (updated-patronage (validate-and-process-patronage 
                safe-support
                patron-influence
                {
                    total-patronage: (get total-patronage project),
                    total-criticism: (get total-criticism project),
                    total-patron-influence: (get total-patron-influence project)
                }
            ))
        )
            (map-set ArtisticProjects
                {project-id: project-id}
                (safe-merge-project-patronage project updated-patronage)
            )
            (ok true)
        )
    )
)

(define-public (submit-artwork-documentation 
    (project-id uint)
    (showcase-id uint)
    (documentation (string-ascii 200)))
    
    (let (
        (project (unwrap! (map-get? ArtisticProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (showcase (unwrap! (map-get? ArtShowcases {project-id: project-id, showcase-id: showcase-id}) ERR_SHOWCASE_INVALID))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-showcase-id showcase-id (get showcase-count project)) ERR_SHOWCASE_INVALID)
        (asserts! (is-eq (get artist project) tx-sender) ERR_CURATOR_ONLY)
        (asserts! (is-eq showcase-id (get current-showcase project)) ERR_SHOWCASE_INVALID)
        
        (map-set ArtShowcases
            {project-id: project-id, showcase-id: showcase-id}
            (merge showcase
                {
                    status: "CRITIQUE_PENDING",
                    artwork-documentation: (some documentation)
                }
            )
        )
        (ok true)
    )
)

(define-public (approve-showcase-completion (project-id uint) (showcase-id uint))
    (let (
        (project (unwrap! (map-get? ArtisticProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (showcase (unwrap! (map-get? ArtShowcases {project-id: project-id, showcase-id: showcase-id}) ERR_SHOWCASE_INVALID))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-showcase-id showcase-id (get showcase-count project)) ERR_SHOWCASE_INVALID)
        (asserts! (is-curator-chief) ERR_CURATOR_ONLY)
        
        (try! (as-contract (stx-transfer? (get budget-allocation showcase) tx-sender (get artist project))))
        
        (map-set ArtShowcases
            {project-id: project-id, showcase-id: showcase-id}
            (merge showcase {status: "EXHIBITED"})
        )
        
        (map-set ArtisticProjects
            {project-id: project-id}
            (merge project
                {
                    current-showcase: (+ showcase-id u1),
                    status: (if (>= (+ showcase-id u1) (get showcase-count project))
                        "COMPLETED"
                        "EXHIBITION"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-artistic-project (project-id uint))
    (map-get? ArtisticProjects {project-id: project-id})
)

(define-read-only (get-art-showcase (project-id uint) (showcase-id uint))
    (map-get? ArtShowcases {project-id: project-id, showcase-id: showcase-id})
)

(define-read-only (get-patron-support (project-id uint) (patron principal))
    (map-get? PatronSupport {project-id: project-id, patron: patron})
)

(define-read-only (get-project-verdict (project-id uint))
    (let ((project (unwrap! (map-get? ArtisticProjects {project-id: project-id}) ERR_INVALID_PROJECT))
          (current-block (get-current-block-height)))
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (if (>= current-block (get exhibition-close project))
            (let (
                (total-influence (get total-patron-influence project))
                (patronage-support (get total-patronage project))
            )
                (if (and
                    (> total-influence u0)
                    (>= (* patronage-support u1000) (* total-influence PATRON_APPROVAL))
                )
                    (ok "COMMISSIONED")
                    (ok "DECLINED")
                )
            )
            (ok "EXHIBITION_ACTIVE")
        )
    )
)

(define-read-only (get-project-counter)
    (var-get project-counter)
)

(define-read-only (get-patron-investments (patron principal))
    (default-to { total-invested: u0 } (map-get? PatronInvestments { patron: patron }))
)