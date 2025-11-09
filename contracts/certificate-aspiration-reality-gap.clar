;; title: certificate-aspiration-reality-gap
;; version: 1.0.0
;; summary: Quantifies distance between intention and completion
;; description: Measures the gap between students' stated goals and actual outcomes,
;;              tracking commitments, progress, and completion status

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-percentage (err u203))
(define-constant err-invalid-timeline (err u204))
(define-constant err-course-inactive (err u205))
(define-constant err-commitment-not-found (err u206))
(define-constant err-milestone-not-found (err u207))

(define-constant completion-threshold u100)
(define-constant high-gap-threshold u50)
(define-constant medium-gap-threshold u25)

;; data vars
(define-data-var total-commitments uint u0)
(define-data-var total-completions uint u0)
(define-data-var total-milestones uint u0)
(define-data-var aggregate-gap-sum uint u0)

;; data maps

;; Course registry
(define-map course-registry
  { course-id: uint }
  {
    course-title: (string-ascii 100),
    estimated-duration-weeks: uint,
    total-checkpoints: uint,
    created-by: principal,
    active: bool
  }
)

;; Student commitments when enrolling
(define-map student-commitments
  { student: principal, course-id: uint }
  {
    commitment-date: uint,
    stated-completion-weeks: uint,
    stated-hours-per-week: uint,
    confidence-level: uint,
    target-completion-date: uint,
    personal-goal: (string-ascii 200)
  }
)

;; Actual progress tracking
(define-map progress-reality
  { student: principal, course-id: uint }
  {
    actual-weeks-elapsed: uint,
    actual-hours-logged: uint,
    progress-percentage: uint,
    checkpoints-completed: uint,
    last-activity: uint,
    completion-status: bool,
    completion-date: (optional uint)
  }
)

;; Milestone tracking
(define-map milestone-records
  { student: principal, course-id: uint, milestone-id: uint }
  {
    planned-date: uint,
    actual-date: (optional uint),
    delay-days: uint,
    milestone-name: (string-ascii 50),
    completed: bool
  }
)

;; Gap measurements
(define-map aspiration-reality-gaps
  { student: principal, course-id: uint }
  {
    timeline-gap-percentage: uint,
    effort-gap-percentage: uint,
    progress-gap-percentage: uint,
    completion-probability: uint,
    gap-severity: (string-ascii 20),
    last-calculated: uint
  }
)

;; Milestone counter per student per course
(define-map milestone-counters
  { student: principal, course-id: uint }
  { count: uint }
)

;; public functions

;; Register a new course
(define-public (register-course 
    (course-id uint) 
    (title (string-ascii 100)) 
    (duration-weeks uint)
    (checkpoints uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? course-registry { course-id: course-id })) err-already-exists)
    
    (map-set course-registry
      { course-id: course-id }
      {
        course-title: title,
        estimated-duration-weeks: duration-weeks,
        total-checkpoints: checkpoints,
        created-by: tx-sender,
        active: true
      }
    )
    (ok true)
  )
)

;; Create commitment when enrolling
(define-public (create-commitment
    (course-id uint)
    (completion-weeks uint)
    (hours-per-week uint)
    (confidence uint)
    (goal (string-ascii 200)))
  (let
    (
      (course (unwrap! (map-get? course-registry { course-id: course-id }) err-not-found))
      (current-height stacks-block-height)
      (target-date (+ current-height (* completion-weeks u1008)))
    )
    (asserts! (get active course) err-course-inactive)
    (asserts! (<= confidence u100) err-invalid-percentage)
    (asserts! (is-none (map-get? student-commitments { student: tx-sender, course-id: course-id })) err-already-exists)
    
    (map-set student-commitments
      { student: tx-sender, course-id: course-id }
      {
        commitment-date: current-height,
        stated-completion-weeks: completion-weeks,
        stated-hours-per-week: hours-per-week,
        confidence-level: confidence,
        target-completion-date: target-date,
        personal-goal: goal
      }
    )
    
    (map-set progress-reality
      { student: tx-sender, course-id: course-id }
      {
        actual-weeks-elapsed: u0,
        actual-hours-logged: u0,
        progress-percentage: u0,
        checkpoints-completed: u0,
        last-activity: current-height,
        completion-status: false,
        completion-date: none
      }
    )
    
    (map-set milestone-counters
      { student: tx-sender, course-id: course-id }
      { count: u0 }
    )
    
    (var-set total-commitments (+ (var-get total-commitments) u1))
    (ok true)
  )
)

;; Update actual progress
(define-public (update-progress
    (course-id uint)
    (weeks-elapsed uint)
    (hours-logged uint)
    (progress-pct uint)
    (checkpoints uint))
  (let
    (
      (progress (unwrap! (map-get? progress-reality { student: tx-sender, course-id: course-id }) err-commitment-not-found))
      (current-height stacks-block-height)
    )
    (asserts! (<= progress-pct u100) err-invalid-percentage)
    
    (map-set progress-reality
      { student: tx-sender, course-id: course-id }
      (merge progress {
        actual-weeks-elapsed: weeks-elapsed,
        actual-hours-logged: hours-logged,
        progress-percentage: progress-pct,
        checkpoints-completed: checkpoints,
        last-activity: current-height
      })
    )
    (ok true)
  )
)

;; Add milestone
(define-public (add-milestone
    (course-id uint)
    (planned-date uint)
    (name (string-ascii 50)))
  (let
    (
      (counter (unwrap! (map-get? milestone-counters { student: tx-sender, course-id: course-id }) err-commitment-not-found))
      (milestone-id (+ (get count counter) u1))
    )
    (map-set milestone-records
      { student: tx-sender, course-id: course-id, milestone-id: milestone-id }
      {
        planned-date: planned-date,
        actual-date: none,
        delay-days: u0,
        milestone-name: name,
        completed: false
      }
    )
    
    (map-set milestone-counters
      { student: tx-sender, course-id: course-id }
      { count: milestone-id }
    )
    
    (var-set total-milestones (+ (var-get total-milestones) u1))
    (ok milestone-id)
  )
)

;; Complete milestone
(define-public (complete-milestone (course-id uint) (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestone-records { student: tx-sender, course-id: course-id, milestone-id: milestone-id }) err-milestone-not-found))
      (current-height stacks-block-height)
      (delay (if (> current-height (get planned-date milestone))
                (- current-height (get planned-date milestone))
                u0))
    )
    (map-set milestone-records
      { student: tx-sender, course-id: course-id, milestone-id: milestone-id }
      (merge milestone {
        actual-date: (some current-height),
        delay-days: delay,
        completed: true
      })
    )
    (ok true)
  )
)

;; Mark course as completed
(define-public (mark-completed (course-id uint))
  (let
    (
      (progress (unwrap! (map-get? progress-reality { student: tx-sender, course-id: course-id }) err-commitment-not-found))
      (current-height stacks-block-height)
    )
    (map-set progress-reality
      { student: tx-sender, course-id: course-id }
      (merge progress {
        completion-status: true,
        completion-date: (some current-height),
        progress-percentage: u100
      })
    )
    (var-set total-completions (+ (var-get total-completions) u1))
    (ok true)
  )
)

;; Calculate and store gap metrics
(define-public (calculate-gap (course-id uint))
  (let
    (
      (commitment (unwrap! (map-get? student-commitments { student: tx-sender, course-id: course-id }) err-commitment-not-found))
      (progress (unwrap! (map-get? progress-reality { student: tx-sender, course-id: course-id }) err-commitment-not-found))
      (current-height stacks-block-height)
      
      (expected-weeks (get stated-completion-weeks commitment))
      (actual-weeks (get actual-weeks-elapsed progress))
      (timeline-gap (if (and (> expected-weeks u0) (> actual-weeks expected-weeks))
                      (/ (* (- actual-weeks expected-weeks) u100) expected-weeks)
                      u0))
      
      (expected-hours (* expected-weeks (get stated-hours-per-week commitment)))
      (actual-hours (get actual-hours-logged progress))
      (effort-gap (if (and (> expected-hours u0) (< actual-hours expected-hours))
                    (/ (* (- expected-hours actual-hours) u100) expected-hours)
                    u0))
      
      (expected-progress (if (> expected-weeks u0)
                           (/ (* actual-weeks u100) expected-weeks)
                           u0))
      (actual-progress (get progress-percentage progress))
      (progress-gap (if (> expected-progress actual-progress)
                      (- expected-progress actual-progress)
                      u0))
      
      (avg-gap (/ (+ timeline-gap (+ effort-gap progress-gap)) u3))
      (probability (if (> avg-gap u0) (- u100 (min avg-gap u100)) u100))
      (severity (if (>= avg-gap high-gap-threshold)
                  "high"
                  (if (>= avg-gap medium-gap-threshold)
                    "medium"
                    "low")))
    )
    (map-set aspiration-reality-gaps
      { student: tx-sender, course-id: course-id }
      {
        timeline-gap-percentage: timeline-gap,
        effort-gap-percentage: effort-gap,
        progress-gap-percentage: progress-gap,
        completion-probability: probability,
        gap-severity: severity,
        last-calculated: current-height
      }
    )
    (var-set aggregate-gap-sum (+ (var-get aggregate-gap-sum) avg-gap))
    (ok avg-gap)
  )
)

;; read only functions

;; Get course info
(define-read-only (get-course (course-id uint))
  (map-get? course-registry { course-id: course-id })
)

;; Get student commitment
(define-read-only (get-commitment (student principal) (course-id uint))
  (map-get? student-commitments { student: student, course-id: course-id })
)

;; Get actual progress
(define-read-only (get-progress (student principal) (course-id uint))
  (map-get? progress-reality { student: student, course-id: course-id })
)

;; Get milestone
(define-read-only (get-milestone (student principal) (course-id uint) (milestone-id uint))
  (map-get? milestone-records { student: student, course-id: course-id, milestone-id: milestone-id })
)

;; Get gap metrics
(define-read-only (get-gap-metrics (student principal) (course-id uint))
  (map-get? aspiration-reality-gaps { student: student, course-id: course-id })
)

;; Get milestone count
(define-read-only (get-milestone-count (student principal) (course-id uint))
  (default-to u0 (get count (map-get? milestone-counters { student: student, course-id: course-id })))
)

;; Check if commitment exists
(define-read-only (has-commitment (student principal) (course-id uint))
  (is-some (map-get? student-commitments { student: student, course-id: course-id }))
)

;; Get overall statistics
(define-read-only (get-statistics)
  (let
    (
      (commitments (var-get total-commitments))
      (completions (var-get total-completions))
      (completion-rate (if (> commitments u0)
                         (/ (* completions u100) commitments)
                         u0))
      (avg-gap (if (> commitments u0)
                 (/ (var-get aggregate-gap-sum) commitments)
                 u0))
    )
    (ok {
      total-commitments: commitments,
      total-completions: completions,
      completion-rate: completion-rate,
      total-milestones: (var-get total-milestones),
      average-gap: avg-gap
    })
  )
)

;; private functions

;; Helper to get minimum of two values
(define-private (min (a uint) (b uint))
  (if (< a b) a b)
)

