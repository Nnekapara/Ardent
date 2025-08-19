;; Ardent - Advanced community challenges and mentorship rewards
;; Subsidiary contract to SkillSats-Rewards for premium features

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_NOT_FOUND (err u301))
(define-constant ERR_INVALID_AMOUNT (err u302))
(define-constant ERR_INSUFFICIENT_POINTS (err u303))
(define-constant ERR_CHALLENGE_FULL (err u304))
(define-constant ERR_CHALLENGE_ENDED (err u305))
(define-constant ERR_ALREADY_PARTICIPATED (err u306))
(define-constant ERR_NOT_PARTICIPANT (err u307))
(define-constant ERR_INVALID_STATUS (err u308))
(define-constant ERR_MENTORSHIP_FULL (err u309))
(define-constant ERR_ALREADY_MENTOR (err u310))
(define-constant ERR_ALREADY_MENTEE (err u311))
(define-constant ERR_INVALID_DURATION (err u312))
(define-constant ERR_QUEST_LOCKED (err u313))
(define-constant ERR_PREREQUISITES_NOT_MET (err u314))

;; Challenge Types
(define-constant CHALLENGE_TYPE_INDIVIDUAL "individual")
(define-constant CHALLENGE_TYPE_TEAM "team")
(define-constant CHALLENGE_TYPE_COMMUNITY "community")

;; Challenge Status
(define-constant STATUS_ACTIVE "active")
(define-constant STATUS_COMPLETED "completed")
(define-constant STATUS_CANCELLED "cancelled")

;; Mentorship Status
(define-constant MENTORSHIP_ACTIVE "active")
(define-constant MENTORSHIP_COMPLETED "completed")
(define-constant MENTORSHIP_CANCELLED "cancelled")

;; Quest Difficulty Levels
(define-constant DIFFICULTY_BEGINNER u1)
(define-constant DIFFICULTY_INTERMEDIATE u2)
(define-constant DIFFICULTY_ADVANCED u3)
(define-constant DIFFICULTY_EXPERT u4)

;; Point Multipliers
(define-constant CHALLENGE_COMPLETION_MULTIPLIER u150) ;; 1.5x
(define-constant MENTORSHIP_COMPLETION_MULTIPLIER u200) ;; 2.0x
(define-constant QUEST_BASE_POINTS u500)

;; Data Variables
(define-data-var skillsats-rewards-contract (optional principal) none)
(define-data-var next-challenge-id uint u1)
(define-data-var next-mentorship-id uint u1)
(define-data-var next-quest-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5%
(define-data-var community-treasury uint u0)

;; Data Maps

;; Community Challenges
(define-map challenges
  { challenge-id: uint }
  {
    title: (string-ascii 128),
    description: (string-ascii 512),
    challenge-type: (string-ascii 32),
    creator: principal,
    start-block: uint,
    end-block: uint,
    max-participants: uint,
    current-participants: uint,
    reward-pool: uint,
    entry-fee: uint,
    status: (string-ascii 32),
    winner: (optional principal),
    created-at: uint
  }
)

;; Challenge Participants
(define-map challenge-participants
  { challenge-id: uint, participant: principal }
  {
    joined-at: uint,
    submission: (optional (string-ascii 256)),
    score: uint,
    completed: bool
  }
)

;; Mentorship Programs
(define-map mentorship-programs
  { mentorship-id: uint }
  {
    mentor: principal,
    mentee: principal,
    subject: (string-ascii 128),
    duration-blocks: uint,
    start-block: uint,
    end-block: uint,
    mentor-rate: uint, ;; points per session
    total-sessions: uint,
    completed-sessions: uint,
    status: (string-ascii 32),
    created-at: uint
  }
)

;; Mentorship Sessions
(define-map mentorship-sessions
  { mentorship-id: uint, session-id: uint }
  {
    scheduled-block: uint,
    completed-block: (optional uint),
    duration: uint,
    mentor-notes: (optional (string-ascii 256)),
    mentee-rating: (optional uint),
    points-awarded: uint
  }
)

;; Learning Quests (Progressive challenges)
(define-map learning-quests
  { quest-id: uint }
  {
    title: (string-ascii 128),
    description: (string-ascii 512),
    difficulty: uint,
    prerequisites: (list 10 uint), ;; List of required quest IDs
    reward-points: uint,
    estimated-duration: uint,
    created-by: principal,
    active: bool,
    created-at: uint
  }
)

;; User Quest Progress
(define-map user-quest-progress
  { user: principal, quest-id: uint }
  {
    started-at: uint,
    completed-at: (optional uint),
    progress-percentage: uint,
    current-step: uint,
    total-steps: uint
  }
)

;; User Mentorship History
(define-map user-mentorship-stats
  { user: principal }
  {
    total-as-mentor: uint,
    total-as-mentee: uint,
    mentor-rating: uint, ;; Average rating * 100
    mentee-rating: uint, ;; Average rating * 100
    total-sessions-given: uint,
    total-sessions-received: uint
  }
)

;; Community Leaderboards
(define-map community-leaderboard
  { period: (string-ascii 16), rank: uint } ;; "weekly", "monthly", "all-time"
  {
    user: principal,
    points-earned: uint,
    challenges-won: uint,
    last-updated: uint
  }
)

;; Helper Functions

;; Get current block height
(define-private (get-current-block)
  stacks-block-height
)

;; Calculate challenge reward distribution
(define-private (calculate-challenge-rewards (reward-pool uint) (participants uint))
  (if (> participants u0)
    {
      winner: (/ (* reward-pool u60) u100), ;; 60% to winner
      runner-up: (/ (* reward-pool u25) u100), ;; 25% to runner-up
      participation: (/ (* reward-pool u15) u100) ;; 15% split among others
    }
    {
      winner: u0,
      runner-up: u0,
      participation: u0
    }
  )
)

;; Check if user meets quest prerequisites
(define-private (check-quest-prerequisites (user principal) (prerequisites (list 10 uint)))
  (fold check-single-prerequisite prerequisites true)
)

(define-private (check-single-prerequisite (quest-id uint) (acc bool))
  (if (not acc)
    false
    (is-some (get completed-at (default-to 
      {
        started-at: u0,
        completed-at: none,
        progress-percentage: u0,
        current-step: u0,
        total-steps: u0
      }
      (map-get? user-quest-progress { user: tx-sender, quest-id: quest-id }))))
  )
)

;; Initialize user mentorship stats if not exists
(define-private (init-mentorship-stats (user principal))
  (if (is-none (map-get? user-mentorship-stats { user: user }))
    (map-set user-mentorship-stats
      { user: user }
      {
        total-as-mentor: u0,
        total-as-mentee: u0,
        mentor-rating: u0,
        mentee-rating: u0,
        total-sessions-given: u0,
        total-sessions-received: u0
      }
    )
    true
  )
)

;; Public Functions

;; Set SkillSats-Rewards contract reference (admin only)
(define-public (set-skillsats-contract (contract-principal principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set skillsats-rewards-contract (some contract-principal))
    (ok true)
  )
)

;; Create Community Challenge
(define-public (create-challenge (title (string-ascii 128))
                                (description (string-ascii 512))
                                (challenge-type (string-ascii 32))
                                (duration-blocks uint)
                                (max-participants uint)
                                (entry-fee uint))
  (let
    (
      (challenge-id (var-get next-challenge-id))
      (current-block (get-current-block))
      (end-block (+ current-block duration-blocks))
    )
    (asserts! (> duration-blocks u0) ERR_INVALID_DURATION)
    (asserts! (> max-participants u0) ERR_INVALID_AMOUNT)
    
    (map-set challenges
      { challenge-id: challenge-id }
      {
        title: title,
        description: description,
        challenge-type: challenge-type,
        creator: tx-sender,
        start-block: current-block,
        end-block: end-block,
        max-participants: max-participants,
        current-participants: u0,
        reward-pool: u0,
        entry-fee: entry-fee,
        status: STATUS_ACTIVE,
        winner: none,
        created-at: current-block
      }
    )
    
    (var-set next-challenge-id (+ challenge-id u1))
    (ok challenge-id)
  )
)

;; Join Challenge
(define-public (join-challenge (challenge-id uint))
  (let
    (
      (challenge-data (map-get? challenges { challenge-id: challenge-id }))
      (current-block (get-current-block))
    )
    (asserts! (is-some challenge-data) ERR_NOT_FOUND)
    
    (let
      (
        (challenge (unwrap-panic challenge-data))
        (current-participants (get current-participants challenge))
        (max-participants (get max-participants challenge))
        (entry-fee (get entry-fee challenge))
        (end-block (get end-block challenge))
      )
      (asserts! (< current-block end-block) ERR_CHALLENGE_ENDED)
      (asserts! (< current-participants max-participants) ERR_CHALLENGE_FULL)
      (asserts! (is-eq (get status challenge) STATUS_ACTIVE) ERR_INVALID_STATUS)
      (asserts! (is-none (map-get? challenge-participants { challenge-id: challenge-id, participant: tx-sender })) ERR_ALREADY_PARTICIPATED)
      
      ;; Add participant
      (map-set challenge-participants
        { challenge-id: challenge-id, participant: tx-sender }
        {
          joined-at: current-block,
          submission: none,
          score: u0,
          completed: false
        }
      )
      
      ;; Update challenge
      (map-set challenges
        { challenge-id: challenge-id }
        (merge challenge {
          current-participants: (+ current-participants u1),
          reward-pool: (+ (get reward-pool challenge) entry-fee)
        })
      )
      
      (ok true)
    )
  )
)

;; Submit Challenge Entry
(define-public (submit-challenge-entry (challenge-id uint) (submission (string-ascii 256)))
  (let
    (
      (challenge-data (map-get? challenges { challenge-id: challenge-id }))
      (participant-data (map-get? challenge-participants { challenge-id: challenge-id, participant: tx-sender }))
      (current-block (get-current-block))
    )
    (asserts! (is-some challenge-data) ERR_NOT_FOUND)
    (asserts! (is-some participant-data) ERR_NOT_PARTICIPANT)
    
    (let
      (
        (challenge (unwrap-panic challenge-data))
        (participant (unwrap-panic participant-data))
        (end-block (get end-block challenge))
      )
      (asserts! (< current-block end-block) ERR_CHALLENGE_ENDED)
      (asserts! (is-eq (get status challenge) STATUS_ACTIVE) ERR_INVALID_STATUS)
      
      ;; Update participant submission
      (map-set challenge-participants
        { challenge-id: challenge-id, participant: tx-sender }
        (merge participant {
          submission: (some submission),
          completed: true
        })
      )
      
      (ok true)
    )
  )
)

;; Create Mentorship Program
(define-public (create-mentorship (mentee principal)
                                 (subject (string-ascii 128))
                                 (duration-blocks uint)
                                 (rate-per-session uint))
  (let
    (
      (mentorship-id (var-get next-mentorship-id))
      (current-block (get-current-block))
      (end-block (+ current-block duration-blocks))
    )
    (asserts! (not (is-eq tx-sender mentee)) ERR_UNAUTHORIZED)
    (asserts! (> duration-blocks u0) ERR_INVALID_DURATION)
    (asserts! (> rate-per-session u0) ERR_INVALID_AMOUNT)
    
    ;; Initialize mentorship stats for both users
    (init-mentorship-stats tx-sender)
    (init-mentorship-stats mentee)
    
    (map-set mentorship-programs
      { mentorship-id: mentorship-id }
      {
        mentor: tx-sender,
        mentee: mentee,
        subject: subject,
        duration-blocks: duration-blocks,
        start-block: current-block,
        end-block: end-block,
        mentor-rate: rate-per-session,
        total-sessions: u0,
        completed-sessions: u0,
        status: MENTORSHIP_ACTIVE,
        created-at: current-block
      }
    )
    
    (var-set next-mentorship-id (+ mentorship-id u1))
    (ok mentorship-id)
  )
)

;; Complete Mentorship Session
(define-public (complete-mentorship-session (mentorship-id uint)
                                           (session-id uint)
                                           (duration uint)
                                           (mentor-notes (string-ascii 256)))
  (let
    (
      (mentorship-data (map-get? mentorship-programs { mentorship-id: mentorship-id }))
      (current-block (get-current-block))
    )
    (asserts! (is-some mentorship-data) ERR_NOT_FOUND)
    
    (let
      (
        (mentorship (unwrap-panic mentorship-data))
        (mentor (get mentor mentorship))
        (mentee (get mentee mentorship))
      )
      (asserts! (is-eq tx-sender mentor) ERR_UNAUTHORIZED)
      (asserts! (is-eq (get status mentorship) MENTORSHIP_ACTIVE) ERR_INVALID_STATUS)
      
      (let
        (
          (mentor-rate (get mentor-rate mentorship))
          (points-to-award (/ (* mentor-rate duration) u60)) ;; Rate per minute
          (completed-sessions (+ (get completed-sessions mentorship) u1))
        )
        ;; Record session
        (map-set mentorship-sessions
          { mentorship-id: mentorship-id, session-id: session-id }
          {
            scheduled-block: current-block,
            completed-block: (some current-block),
            duration: duration,
            mentor-notes: (some mentor-notes),
            mentee-rating: none,
            points-awarded: points-to-award
          }
        )
        
        ;; Update mentorship progress
        (map-set mentorship-programs
          { mentorship-id: mentorship-id }
          (merge mentorship {
            completed-sessions: completed-sessions
          })
        )
        
        ;; Update mentor stats
        (let
          (
            (mentor-stats (unwrap-panic (map-get? user-mentorship-stats { user: mentor })))
          )
          (map-set user-mentorship-stats
            { user: mentor }
            (merge mentor-stats {
              total-sessions-given: (+ (get total-sessions-given mentor-stats) u1)
            })
          )
        )
        
        ;; Update mentee stats
        (let
          (
            (mentee-stats (unwrap-panic (map-get? user-mentorship-stats { user: mentee })))
          )
          (map-set user-mentorship-stats
            { user: mentee }
            (merge mentee-stats {
              total-sessions-received: (+ (get total-sessions-received mentee-stats) u1)
            })
          )
        )
        
        (ok points-to-award)
      )
    )
  )
)

;; Create Learning Quest
(define-public (create-quest (title (string-ascii 128))
                            (description (string-ascii 512))
                            (difficulty uint)
                            (prerequisites (list 10 uint))
                            (estimated-duration uint)
                            (total-steps uint))
  (let
    (
      (quest-id (var-get next-quest-id))
      (current-block (get-current-block))
      (reward-points (* QUEST_BASE_POINTS difficulty))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (and (>= difficulty DIFFICULTY_BEGINNER) (<= difficulty DIFFICULTY_EXPERT)) ERR_INVALID_AMOUNT)
    (asserts! (> total-steps u0) ERR_INVALID_AMOUNT)
    
    (map-set learning-quests
      { quest-id: quest-id }
      {
        title: title,
        description: description,
        difficulty: difficulty,
        prerequisites: prerequisites,
        reward-points: reward-points,
        estimated-duration: estimated-duration,
        created-by: tx-sender,
        active: true,
        created-at: current-block
      }
    )
    
    (var-set next-quest-id (+ quest-id u1))
    (ok quest-id)
  )
)

;; Start Learning Quest
(define-public (start-quest (quest-id uint))
  (let
    (
      (quest-data (map-get? learning-quests { quest-id: quest-id }))
      (current-block (get-current-block))
    )
    (asserts! (is-some quest-data) ERR_NOT_FOUND)
    
    (let
      (
        (quest (unwrap-panic quest-data))
        (prerequisites (get prerequisites quest))
      )
      (asserts! (get active quest) ERR_QUEST_LOCKED)
      (asserts! (check-quest-prerequisites tx-sender prerequisites) ERR_PREREQUISITES_NOT_MET)
      (asserts! (is-none (map-get? user-quest-progress { user: tx-sender, quest-id: quest-id })) ERR_ALREADY_PARTICIPATED)
      
      (map-set user-quest-progress
        { user: tx-sender, quest-id: quest-id }
        {
          started-at: current-block,
          completed-at: none,
          progress-percentage: u0,
          current-step: u1,
          total-steps: u10 ;; Default total steps
        }
      )
      
      (ok true)
    )
  )
)

;; Update Quest Progress
(define-public (update-quest-progress (quest-id uint) (steps-completed uint))
  (let
    (
      (progress-data (map-get? user-quest-progress { user: tx-sender, quest-id: quest-id }))
      (current-block (get-current-block))
    )
    (asserts! (is-some progress-data) ERR_NOT_FOUND)
    
    (let
      (
        (progress (unwrap-panic progress-data))
        (total-steps (get total-steps progress))
        (new-progress-percentage (/ (* steps-completed u100) total-steps))
        (is-completed (>= steps-completed total-steps))
      )
      (map-set user-quest-progress
        { user: tx-sender, quest-id: quest-id }
        (merge progress {
          progress-percentage: new-progress-percentage,
          current-step: steps-completed,
          completed-at: (if is-completed (some current-block) none)
        })
      )
      
      (ok new-progress-percentage)
    )
  )
)

;; Read-only Functions

;; Get Challenge
(define-read-only (get-challenge (challenge-id uint))
  (map-get? challenges { challenge-id: challenge-id })
)

;; Get Challenge Participant
(define-read-only (get-challenge-participant (challenge-id uint) (participant principal))
  (map-get? challenge-participants { challenge-id: challenge-id, participant: participant })
)

;; Get Mentorship Program
(define-read-only (get-mentorship (mentorship-id uint))
  (map-get? mentorship-programs { mentorship-id: mentorship-id })
)

;; Get Mentorship Session
(define-read-only (get-mentorship-session (mentorship-id uint) (session-id uint))
  (map-get? mentorship-sessions { mentorship-id: mentorship-id, session-id: session-id })
)

;; Get Learning Quest
(define-read-only (get-quest (quest-id uint))
  (map-get? learning-quests { quest-id: quest-id })
)

;; Get User Quest Progress
(define-read-only (get-user-quest-progress (user principal) (quest-id uint))
  (map-get? user-quest-progress { user: user, quest-id: quest-id })
)

;; Get User Mentorship Stats
(define-read-only (get-user-mentorship-stats (user principal))
  (map-get? user-mentorship-stats { user: user })
)

;; Get Platform Stats
(define-read-only (get-platform-stats)
  {
    next-challenge-id: (var-get next-challenge-id),
    next-mentorship-id: (var-get next-mentorship-id),
    next-quest-id: (var-get next-quest-id),
    community-treasury: (var-get community-treasury),
    skillsats-contract: (var-get skillsats-rewards-contract)
  }
)

;; Get Contract Owner
(define-read-only (get-contract-owner)
  CONTRACT_OWNER
)