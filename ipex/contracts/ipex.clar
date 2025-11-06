;; Intellectual Property Rights Management
;; Enables creators to register, manage, and monetize intellectual property rights
;; with transparent licensing, royalty distribution, and usage tracking

;; Define NFT trait locally instead of importing from an external contract
(define-trait digital-asset-trait
  (
    ;; Last token ID, limited to uint range
    (get-last-token-id () (response uint uint))
    ;; URI for metadata associated with the token
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
    ;; Owner of a specific token
    (get-owner (uint) (response (optional principal) uint))
    ;; Transfer token to a new principal
    (transfer (uint principal principal) (response bool uint))
  )
)

;; Intellectual property registrations
(define-map ip-registrations
  { ip-id: uint }
  {
    title: (string-utf8 256),
    description: (string-utf8 1024),
    author: principal,
    created-at: uint,
    content-type: (string-ascii 32),     ;; "image", "music", "text", "code", "video", "design", etc.
    content-hash: (buff 64),        ;; Hash of the IP content
    status: (string-ascii 16),      ;; "registered", "disputed", "revoked"
    digital-token-contract: (optional principal),  ;; Optional NFT contract for this IP
    digital-token-id: (optional uint),        ;; Optional NFT ID within the contract
    public-domain: bool,            ;; Whether the work is in the public domain
    registration-expiry: (optional uint)  ;; Optional block height when registration expires
  }
)

;; IP ownership shares (can be fractional)
(define-map ip-ownership-shares
  { ip-id: uint, stakeholder: principal }
  {
    ownership-percentage: uint,         ;; Out of 10000 (e.g., 5000 = 50%)
    acquired-at: uint,
    acquired-from: (optional principal)
  }
)

;; License templates
(define-map license-templates
  { license-template-id: uint }
  {
    name: (string-utf8 64),
    description: (string-utf8 1024),
    author: principal,
    created-at: uint,
    permitted-uses: (list 10 (string-ascii 32)),  ;; e.g., "reproduce", "distribute", "derivative", "commercial"
    pricing-model: (string-ascii 16),        ;; "one-time", "recurring", "usage-based", "free"
    standard-fee: uint,                          ;; Default fee amount
    standard-duration: (optional uint),          ;; Default duration in blocks
    transferable: bool,                         ;; Whether license can be transferred
    exclusivity-available: bool,                ;; Whether exclusive licenses are available
    territory-restricted: bool,                 ;; Whether license can be territory-restricted
    template-uri: (string-utf8 256)             ;; URI to the full legal template
  }
)

;; Granted licenses
(define-map active-licenses
  { license-id: uint }
  {
    ip-id: uint,          ;; The IP being licensed
    license-template-id: uint,              ;; The license template used
    grantor: principal,            ;; Entity granting the license
    grantee: principal,            ;; Entity receiving the license
    granted-at: uint,
    expires-at: (optional uint),
    fee-paid: uint,
    territory: (optional (string-ascii 64)),
    exclusive: bool,
    active: bool,
    usage-counter: uint,            ;; Counter for usage-based licensing
    max-usage: (optional uint),     ;; Max allowed usage
    custom-terms: (optional (string-utf8 1024)),
    revoked: bool,
    revoked-reason: (optional (string-utf8 256))
  }
)

;; Usage logs for IP
(define-map ip-usage-records
  { ip-id: uint, usage-record-id: uint }
  {
    user: principal,
    license-id: (optional uint),
    usage-type: (string-ascii 32),
    platform: (string-ascii 64),
    usage-hash: (buff 32),          ;; Hash of usage evidence
    timestamp: uint,
    revenue-generated: (optional uint),
    verified: bool,
    verifier: (optional principal)
  }
)

;; Royalty recipients
(define-map royalty-recipients
  { ip-id: uint, beneficiary: principal }
  {
    allocation-percentage: uint,         ;; Out of 10000
    beneficiary-type: (string-ascii 16),  ;; "creator", "collaborator", "label", "publisher", etc.
    active: bool
  }
)

;; Royalty payments
(define-map payment-records
  { payment-id: uint }
  {
    ip-id: uint,
    license-id: (optional uint),
    payer: principal,
    amount: uint,
    timestamp: uint,
    usage-record-id: (optional uint),
    payment-type: (string-ascii 16),  ;; "license-fee", "royalty", "settlement"
    distributed: bool
  }
)

;; Dispute records
(define-map ip-disputes
  { dispute-id: uint }
  {
    ip-id: uint,
    claimant: principal,
    filed-at: uint,
    claim-basis: (string-utf8 256),
    evidence-hash: (buff 32),
    status: (string-ascii 16),      ;; "pending", "resolved", "rejected", "withdrawn"
    resolution: (optional (string-utf8 256)),
    resolver: (optional principal),
    resolved-at: (optional uint)
  }
)

;; Derivative works
(define-map derivative-relationships
  { source-ip-id: uint, derived-ip-id: uint }
  {
    relationship-type: (string-ascii 32),  ;; "adaptation", "translation", "remix", etc.
    approved: bool,
    approval-date: (optional uint),
    royalty-percentage: uint        ;; How much goes back to original work
  }
)

;; Next available IDs
(define-data-var next-ip-id uint u0)
(define-data-var next-license-template-id uint u0)
(define-data-var next-license-id uint u0)
(define-data-var next-dispute-id uint u0)
(define-data-var next-payment-id uint u0)
(define-map next-usage-record-id { ip-id: uint } { id: uint })

;; Protocol configuration
(define-data-var protocol-arbitrator principal tx-sender)
(define-data-var protocol-fee-rate uint u250)  ;; 2.5% of transactions
(define-data-var dispute-filing-cost uint u1000000)   ;; 1 STX

;; Validation functions
(define-private (validate-ip-id (ip-id uint))
  (if (< ip-id (var-get next-ip-id))
      (ok ip-id)
      (err u"Invalid IP ID"))
)

(define-private (validate-utf8-256 (text (string-utf8 256)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-utf8-64 (text (string-utf8 64)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-utf8-1024 (text (string-utf8 1024)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-content-hash (content-hash (buff 64)))
  (if (> (len content-hash) u0)
      (ok content-hash)
      (err u"Content hash cannot be empty"))
)

(define-private (validate-license-template-id (license-template-id uint))
  (if (< license-template-id (var-get next-license-template-id))
      (ok license-template-id)
      (err u"Invalid license template ID"))
)

(define-private (validate-license-id (license-id uint))
  (if (< license-id (var-get next-license-id))
      (ok license-id)
      (err u"Invalid license ID"))
)

(define-private (validate-dispute-id (dispute-id uint))
  (if (< dispute-id (var-get next-dispute-id))
      (ok dispute-id)
      (err u"Invalid dispute ID"))
)

(define-private (validate-usage-record-id (ip-id uint) (usage-record-id uint))
  (match (map-get? next-usage-record-id { ip-id: ip-id })
    counter (if (< usage-record-id (get id counter))
               (ok usage-record-id)
               (err u"Invalid usage record ID"))
    (err u"IP ID not found"))
)

(define-private (validate-relationship-type (relationship-type (string-ascii 32)))
  (if (or (is-eq relationship-type "adaptation")
          (or (is-eq relationship-type "translation")
              (or (is-eq relationship-type "remix")
                  (is-eq relationship-type "derivative"))))
      (ok relationship-type)
      (err u"Invalid relationship type"))
)

(define-private (validate-usage-type (usage-type (string-ascii 32)))
  (if (or (is-eq usage-type "online-display")
          (or (is-eq usage-type "broadcast")
              (or (is-eq usage-type "print")
                  (or (is-eq usage-type "merchandise")
                      (is-eq usage-type "performance")))))
      (ok usage-type)
      (err u"Invalid usage type"))
)

(define-private (validate-beneficiary-type (beneficiary-type (string-ascii 16)))
  (if (or (is-eq beneficiary-type "creator")
          (or (is-eq beneficiary-type "collaborator")
              (or (is-eq beneficiary-type "label")
                  (or (is-eq beneficiary-type "publisher")
                      (is-eq beneficiary-type "distributor")))))
      (ok beneficiary-type)
      (err u"Invalid beneficiary type"))
)

(define-private (validate-payment-type (payment-type (string-ascii 16)))
  (if (or (is-eq payment-type "license-fee")
          (or (is-eq payment-type "royalty")
              (is-eq payment-type "settlement")))
      (ok payment-type)
      (err u"Invalid payment type"))
)

;; Register new intellectual property
(define-public (register-intellectual-property
                (title (string-utf8 256))
                (description (string-utf8 1024))
                (content-type (string-ascii 32))
                (content-hash (buff 64))
                (public-domain bool)
                (registration-expiry (optional uint)))
  (let
    ((validated-title-resp (validate-utf8-256 title))
     (validated-description-resp (validate-utf8-1024 description))
     (validated-content-hash-resp (validate-content-hash content-hash))
     (ip-id (var-get next-ip-id)))
    
    ;; Validate parameters
    (asserts! (is-valid-content-type content-type) (err u"Invalid content type"))
    (asserts! (is-ok validated-title-resp) (err (unwrap-err! validated-title-resp (err u"Title validation failed"))))
    (asserts! (is-ok validated-description-resp) (err (unwrap-err! validated-description-resp (err u"Description validation failed"))))
    (asserts! (is-ok validated-content-hash-resp) (err (unwrap-err! validated-content-hash-resp (err u"Content hash validation failed"))))
    
    ;; Create the registration
    (map-set ip-registrations
      { ip-id: ip-id }
      {
        title: (unwrap-panic validated-title-resp),
        description: (unwrap-panic validated-description-resp),
        author: tx-sender,
        created-at: block-height,
        content-type: content-type,
        content-hash: (unwrap-panic validated-content-hash-resp),
        status: "registered",
        digital-token-contract: none,
        digital-token-id: none,
        public-domain: public-domain,
        registration-expiry: registration-expiry
      }
    )
    
    ;; Set initial ownership
    (map-set ip-ownership-shares
      { ip-id: ip-id, stakeholder: tx-sender }
      {
        ownership-percentage: u10000,     ;; 100%
        acquired-at: block-height,
        acquired-from: none
      }
    )
    
    ;; Initialize usage counter
    (map-set next-usage-record-id
      { ip-id: ip-id }
      { id: u0 }
    )
    
    ;; Increment registration ID counter
    (var-set next-ip-id (+ ip-id u1))
    
    (ok ip-id)
  )
)

;; Check if IP type is valid
(define-private (is-valid-content-type (content-type (string-ascii 32)))
  (or (is-eq content-type "image")
      (or (is-eq content-type "music")
          (or (is-eq content-type "text")
              (or (is-eq content-type "code")
                  (or (is-eq content-type "video")
                      (is-eq content-type "design"))))))
)

;; Link an NFT to an IP registration
(define-public (link-digital-token-to-ip
                (ip-id uint)
                (digital-token-contract principal)
                (digital-token-id uint))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id)))
    
    ;; Validate registration ID is valid
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp)))
      ;; Get the registration
      (let ((ip-registration (unwrap! (map-get? ip-registrations { ip-id: validated-ip-id }) 
                                  (err u"IP registration not found"))))
        ;; Validate
        (asserts! (is-eq tx-sender (get author ip-registration)) 
                  (err u"Only author can link digital token"))
        (asserts! (is-eq (get status ip-registration) "registered") 
                  (err u"IP not in valid state"))
        
        ;; TODO: In a real implementation, verify NFT ownership
        
        ;; Update registration with NFT info
        (map-set ip-registrations
          { ip-id: validated-ip-id }
          (merge ip-registration 
            { 
              digital-token-contract: (some digital-token-contract),
              digital-token-id: (some digital-token-id)
            }
          )
        )
        
        (ok true)
      )
    )
  )
)

;; Create a license template
(define-public (create-license-template
                (name (string-utf8 64))
                (description (string-utf8 1024))
                (permitted-uses (list 10 (string-ascii 32)))
                (pricing-model (string-ascii 16))
                (standard-fee uint)
                (standard-duration (optional uint))
                (transferable bool)
                (exclusivity-available bool)
                (territory-restricted bool)
                (template-uri (string-utf8 256)))
  (let
    ((validated-name-resp (validate-utf8-64 name))
     (validated-description-resp (validate-utf8-1024 description))
     (license-template-id (var-get next-license-template-id)))
    
    ;; Validate parameters
    (asserts! (is-ok validated-name-resp) 
              (err (unwrap-err! validated-name-resp (err u"Name validation failed"))))
    (asserts! (is-ok validated-description-resp) 
              (err (unwrap-err! validated-description-resp (err u"Description validation failed"))))
    (asserts! (is-valid-pricing-model pricing-model) (err u"Invalid pricing model"))
    (asserts! (> (len permitted-uses) u0) (err u"Must provide at least one permitted use"))
    
    (let
      ((validated-name (unwrap-panic validated-name-resp))
       (validated-description (unwrap-panic validated-description-resp)))
      
      ;; Create the template
      (map-set license-templates
        { license-template-id: license-template-id }
        {
          name: validated-name,
          description: validated-description,
          author: tx-sender,
          created-at: block-height,
          permitted-uses: permitted-uses,
          pricing-model: pricing-model,
          standard-fee: standard-fee,
          standard-duration: standard-duration,
          transferable: transferable,
          exclusivity-available: exclusivity-available,
          territory-restricted: territory-restricted,
          template-uri: template-uri
        }
      )
      
      ;; Increment template ID counter
      (var-set next-license-template-id (+ license-template-id u1))
      
      (ok license-template-id)
    )
  )
)

;; Check if fee type is valid
(define-private (is-valid-pricing-model (pricing-model (string-ascii 16)))
  (or (is-eq pricing-model "one-time")
      (or (is-eq pricing-model "recurring")
          (or (is-eq pricing-model "usage-based")
              (is-eq pricing-model "free"))))
)

;; Grant a license to use IP - split into free and paid versions
;; This version is for free licenses (fee = 0)
(define-public (grant-free-license
                (ip-id uint)
                (license-template-id uint)
                (grantee principal)
                (duration (optional uint))
                (territory (optional (string-ascii 64)))
                (exclusive bool)
                (max-usage (optional uint))
                (custom-terms (optional (string-utf8 1024))))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id))
     (validated-license-template-id-resp (validate-license-template-id license-template-id)))
    
    ;; Check validation results
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    (asserts! (is-ok validated-license-template-id-resp) 
              (err (unwrap-err! validated-license-template-id-resp (err u"Invalid license template ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp))
          (validated-license-template-id (unwrap-panic validated-license-template-id-resp)))
      
      ;; Get registration and template records
      (let ((ip-registration (unwrap! (map-get? ip-registrations { ip-id: validated-ip-id }) 
                                 (err u"IP registration not found")))
            (license-template (unwrap! (map-get? license-templates { license-template-id: validated-license-template-id }) 
                             (err u"License template not found")))
            (ip-ownership (unwrap! (map-get? ip-ownership-shares 
                               { ip-id: validated-ip-id, stakeholder: tx-sender })
                              (err u"Not a stakeholder of this IP")))
            (license-id (var-get next-license-id)))
        
        ;; Validate
        (asserts! (is-eq (get status ip-registration) "registered") 
                  (err u"IP not in valid state"))
        (asserts! (not (get public-domain ip-registration)) 
                  (err u"Public domain works don't require licenses"))
        (asserts! (or (not exclusive) (get exclusivity-available license-template)) 
                  (err u"Exclusive license not available for this template"))
        (asserts! (or (is-none territory) (get territory-restricted license-template)) 
                  (err u"Territory restrictions not available for this template"))
        
        ;; Calculate expiration if duration provided
        (let ((expiry (if (is-some duration)
                          (some (+ block-height (unwrap-panic duration)))
                          (get standard-duration license-template))))
          
          ;; Create the license grant
          (map-set active-licenses
            { license-id: license-id }
            {
              ip-id: validated-ip-id,
              license-template-id: validated-license-template-id,
              grantor: tx-sender,
              grantee: grantee,
              granted-at: block-height,
              expires-at: expiry,
              fee-paid: u0,  ;; Free license
              territory: territory,
              exclusive: exclusive,
              active: true,
              usage-counter: u0,
              max-usage: max-usage,
              custom-terms: custom-terms,
              revoked: false,
              revoked-reason: none
            }
          )
          
          ;; Increment license ID counter
          (var-set next-license-id (+ license-id u1))
          
          (ok license-id)
        )
      )
    )
  )
)

;; Grant a license with payment
(define-public (grant-paid-license
                (ip-id uint)
                (license-template-id uint)
                (grantee principal)
                (fee uint)  ;; Must be > 0
                (duration (optional uint))
                (territory (optional (string-ascii 64)))
                (exclusive bool)
                (max-usage (optional uint))
                (custom-terms (optional (string-utf8 1024))))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id))
     (validated-license-template-id-resp (validate-license-template-id license-template-id)))
    
    ;; Check validation results
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    (asserts! (is-ok validated-license-template-id-resp) 
              (err (unwrap-err! validated-license-template-id-resp (err u"Invalid license template ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp))
          (validated-license-template-id (unwrap-panic validated-license-template-id-resp)))
      
      ;; Get registration and template records
      (let ((ip-registration (unwrap! (map-get? ip-registrations { ip-id: validated-ip-id }) 
                                 (err u"IP registration not found")))
            (license-template (unwrap! (map-get? license-templates { license-template-id: validated-license-template-id }) 
                             (err u"License template not found")))
            (ip-ownership (unwrap! (map-get? ip-ownership-shares 
                               { ip-id: validated-ip-id, stakeholder: tx-sender })
                              (err u"Not a stakeholder of this IP")))
            (license-id (var-get next-license-id))
            (protocol-fee (/ (* fee (var-get protocol-fee-rate)) u10000)))
        
        ;; Validate
        (asserts! (is-eq (get status ip-registration) "registered") 
                  (err u"IP not in valid state"))
        (asserts! (not (get public-domain ip-registration)) 
                  (err u"Public domain works don't require licenses"))
        (asserts! (or (not exclusive) (get exclusivity-available license-template)) 
                  (err u"Exclusive license not available for this template"))
        (asserts! (or (is-none territory) (get territory-restricted license-template)) 
                  (err u"Territory restrictions not available for this template"))
        (asserts! (> fee u0) (err u"Fee must be greater than 0"))
        
        ;; Transfer fee from licensee
        (asserts! (is-ok (stx-transfer? fee grantee (as-contract tx-sender))) 
                  (err u"License fee transfer failed"))
        
        ;; Transfer protocol fee
        (asserts! (is-ok (as-contract (stx-transfer? protocol-fee tx-sender (var-get protocol-arbitrator))))
                  (err u"Protocol fee transfer failed"))
        
        ;; Calculate expiration if duration provided
        (let ((expiry (if (is-some duration)
                          (some (+ block-height (unwrap-panic duration)))
                          (get standard-duration license-template))))
          
          ;; Create the license grant
          (map-set active-licenses
            { license-id: license-id }
            {
              ip-id: validated-ip-id,
              license-template-id: validated-license-template-id,
              grantor: tx-sender,
              grantee: grantee,
              granted-at: block-height,
              expires-at: expiry,
              fee-paid: fee,
              territory: territory,
              exclusive: exclusive,
              active: true,
              usage-counter: u0,
              max-usage: max-usage,
              custom-terms: custom-terms,
              revoked: false,
              revoked-reason: none
            }
          )
          
          ;; Record payment
          (let ((payment-id (var-get next-payment-id)))
            ;; Create payment record
            (map-set payment-records
              { payment-id: payment-id }
              {
                ip-id: validated-ip-id,
                license-id: (some license-id),
                payer: grantee,
                amount: fee,
                timestamp: block-height,
                usage-record-id: none,
                payment-type: "license-fee",
                distributed: true  ;; Simplified for this example
              }
            )
            
            ;; Increment payment ID counter
            (var-set next-payment-id (+ payment-id u1))
          )
          
          ;; Increment license ID counter
          (var-set next-license-id (+ license-id u1))
          
          (ok license-id)
        )
      )
    )
  )
)

;; Record IP usage
(define-public (record-ip-usage
                (ip-id uint)
                (license-id (optional uint))
                (usage-type (string-ascii 32))
                (platform (string-ascii 64))
                (usage-hash (buff 32))
                (revenue-generated (optional uint)))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id))
     (validated-usage-type-resp (validate-usage-type usage-type)))
    
    ;; Validate parameters
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    (asserts! (is-ok validated-usage-type-resp) 
              (err (unwrap-err! validated-usage-type-resp (err u"Invalid usage type"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp))
          (validated-usage-type (unwrap-panic validated-usage-type-resp)))
      
      ;; Get registration and usage counter
      (let ((ip-registration (unwrap! (map-get? ip-registrations 
                                 { ip-id: validated-ip-id }) 
                                (err u"IP registration not found")))
            (usage-counter (unwrap! (map-get? next-usage-record-id 
                                  { ip-id: validated-ip-id }) 
                                   (err u"Counter not found")))
            (usage-record-id (get id usage-counter)))
        
        ;; Validate license if provided
        (if (is-some license-id)
            (let ((license-id-value (unwrap-panic license-id))
                  (validated-license-id-resp (validate-license-id (unwrap-panic license-id))))
              
              (asserts! (is-ok validated-license-id-resp)
                        (err (unwrap-err! validated-license-id-resp (err u"Invalid license ID"))))
              
              (let ((validated-license-id (unwrap-panic validated-license-id-resp))
                    (license (unwrap! (map-get? active-licenses 
                                     { license-id: validated-license-id })
                                    (err u"License not found"))))
                ;; Check license validity
                (asserts! (and (is-eq (get ip-id license) validated-ip-id)
                              (is-eq (get grantee license) tx-sender))
                          (err u"Invalid license for this usage"))
                (asserts! (get active license) (err u"License not active"))
                (asserts! (not (get revoked license)) (err u"License revoked"))
                
                ;; Check license expiration
                (if (is-some (get expires-at license))
                    (asserts! (< block-height (unwrap-panic (get expires-at license))) 
                              (err u"License expired"))
                    true)
                
                ;; Check usage limits
                (if (is-some (get max-usage license))
                    (asserts! (< (get usage-counter license) (unwrap-panic (get max-usage license)))
                              (err u"Usage limit exceeded"))
                    true)
                
                ;; Update usage counter for license
                (map-set active-licenses
                  { license-id: validated-license-id }
                  (merge license { usage-counter: (+ (get usage-counter license) u1) })
                )
              )
            )
            ;; If no license provided, ensure the work is public domain
            (asserts! (get public-domain ip-registration) (err u"Non-public domain works require a license"))
        )
        
        ;; Create the usage record
        (map-set ip-usage-records
          { ip-id: validated-ip-id, usage-record-id: usage-record-id }
          {
            user: tx-sender,
            license-id: license-id,
            usage-type: validated-usage-type,
            platform: platform,
            usage-hash: usage-hash,
            timestamp: block-height,
            revenue-generated: revenue-generated,
            verified: false,
            verifier: none
          }
        )
        
        ;; Increment usage counter
        (map-set next-usage-record-id
          { ip-id: validated-ip-id }
          { id: (+ usage-record-id u1) }
        )
        
        ;; If revenue was generated, process royalty payment
        (if (and (is-some revenue-generated) (> (unwrap-panic revenue-generated) u0))
            (record-usage-royalty validated-ip-id usage-record-id (unwrap-panic revenue-generated))
            (ok usage-record-id))
      )
    )
  )
)

;; Record royalty from usage revenue
(define-public (record-usage-royalty (ip-id uint) (usage-record-id uint) (revenue uint))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp)))
      ;; Validate usage ID with the unwrapped registration ID
      (let ((validated-usage-record-id-resp (validate-usage-record-id validated-ip-id usage-record-id)))
        
        ;; Check if usage ID is valid
        (asserts! (is-ok validated-usage-record-id-resp)
                  (err (unwrap-err! validated-usage-record-id-resp (err u"Invalid usage record ID"))))
        
        (let ((validated-usage-record-id (unwrap-panic validated-usage-record-id-resp))
              (standard-royalty-rate u1000)  ;; 10% standard rate
              (royalty-amount (/ (* revenue standard-royalty-rate) u10000))
              (payment-id (var-get next-payment-id)))
          
          ;; Create payment record
          (map-set payment-records
            { payment-id: payment-id }
            {
              ip-id: validated-ip-id,
              license-id: none,
              payer: tx-sender,
              amount: royalty-amount,
              timestamp: block-height,
              usage-record-id: (some validated-usage-record-id),
              payment-type: "royalty",
              distributed: false
            }
          )
          
          ;; Increment payment ID counter
          (var-set next-payment-id (+ payment-id u1))
          
          ;; Transfer royalty payment
          (asserts! (is-ok (stx-transfer? royalty-amount tx-sender (as-contract tx-sender)))
                    (err u"Royalty payment transfer failed"))
          
          ;; Mark as distributed
          (map-set payment-records
            { payment-id: payment-id }
            (merge (unwrap-panic (map-get? payment-records { payment-id: payment-id }))
              { distributed: true })
          )
          
          (ok payment-id)
        )
      )
    )
  )
)

;; Verify IP usage
(define-public (verify-ip-usage (ip-id uint) (usage-record-id uint))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp)))
      ;; Validate usage ID with the unwrapped registration ID
      (let ((validated-usage-record-id-resp (validate-usage-record-id validated-ip-id usage-record-id)))
        
        ;; Check if usage ID is valid
        (asserts! (is-ok validated-usage-record-id-resp)
                  (err (unwrap-err! validated-usage-record-id-resp (err u"Invalid usage record ID"))))
        
        (let ((validated-usage-record-id (unwrap-panic validated-usage-record-id-resp))
              (ip-registration (unwrap! (map-get? ip-registrations 
                                     { ip-id: validated-ip-id }) 
                                    (err u"IP registration not found")))
              (usage-record (unwrap! (map-get? ip-usage-records 
                             { ip-id: validated-ip-id, usage-record-id: validated-usage-record-id })
                            (err u"Usage record not found"))))
          
          ;; Validate
          (asserts! (or (is-eq tx-sender (get author ip-registration))
                       (is-ip-stakeholder validated-ip-id tx-sender))
                    (err u"Not authorized to verify usage"))
          
          ;; Update usage verification
          (map-set ip-usage-records
            { ip-id: validated-ip-id, usage-record-id: validated-usage-record-id }
            (merge usage-record { 
              verified: true,
              verifier: (some tx-sender)
            })
          )
          
          (ok true)
        )
      )
    )
  )
)

;; Check if principal is an IP owner
(define-private (is-ip-stakeholder (ip-id uint) (user principal))
  (is-some (map-get? ip-ownership-shares { ip-id: ip-id, stakeholder: user }))
)

;; Transfer IP ownership shares
(define-public (transfer-ownership-shares
                (ip-id uint)
                (recipient principal)
                (ownership-percentage uint))
  (let
    ((validated-ip-id-resp (validate-ip-id ip-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-ip-id-resp) 
              (err (unwrap-err! validated-ip-id-resp (err u"Invalid IP ID"))))
    
    (let ((validated-ip-id (unwrap-panic validated-ip-id-resp))
          (ip-registration (unwrap! (map-get? ip-registrations 
                               { ip-id: (unwrap-panic validated-ip-id-resp) }) 
                              (err u"IP registration not found")))
          (sender-ownership (unwrap! (map-get? ip-ownership-shares 
                                   { ip-id: (unwrap-panic validated-ip-id-resp), stakeholder: tx-sender })
                                  (err u"No ownership found")))
          (recipient-ownership (map-get? ip-ownership-shares 
                              { ip-id: (unwrap-panic validated-ip-id-resp), stakeholder: recipient })))
      
      ;; Validate
      (asserts! (is-eq (get status ip-registration) "registered") 
                (err u"IP not in valid state"))
      (asserts! (<= ownership-percentage (get ownership-percentage sender-ownership)) 
                (err u"Insufficient ownership shares"))
      (asserts! (> ownership-percentage u0) 
                (err u"Ownership percentage must be greater than zero"))
      
      ;; Update sender's ownership
      (map-set ip-ownership-shares
        { ip-id: validated-ip-id, stakeholder: tx-sender }
        (merge sender-ownership 
          { ownership-percentage: (- (get ownership-percentage sender-ownership) ownership-percentage) }
        )
      )
      
      ;; Update or create recipient's ownership
      (if (is-some recipient-ownership)
          (map-set ip-ownership-shares
            { ip-id: validated-ip-id, stakeholder: recipient }
            (merge (unwrap-panic recipient-ownership)
              { 
                ownership-percentage: (+ (get ownership-percentage (unwrap-panic recipient-ownership)) 
                                   ownership-percentage),
                acquired-at: block-height,
                acquired-from: (some tx-sender)
              }
            )
          )
          (map-set ip-ownership-shares
            { ip-id: validated-ip-id, stakeholder: recipient }
            {
              ownership-percentage: ownership-percentage,
              acquired-at: block-height,
              acquired-from: (some tx-sender)
            }
          )
      )
      
      (ok true)
    )
  )
)