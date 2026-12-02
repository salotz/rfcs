package schemas

// salotz.036_forge-issue-labels: forge issue/PR label vocabulary.
// Prose: ../README.md

#Axis: "kind" | "impact" | "area" | "intake" | "disposition" | "bot"

#Token: string & =~"^[a-z][a-z0-9-]*$"

#AppliesTo: "issues" | "pull-requests" | "both"

#Label: {
	token:       #Token
	axis:        #Axis
	description: string & =~".+"
	// GitHub label name when it differs from token (space vs hyphen).
	githubName?: string
	appliesTo:   #AppliesTo | *"both"
	botOwned:    bool | *false
}

#AxisRule: {
	axis: #Axis
	min:  int & >=0
	// -1 means unbounded (zero or more).
	max: int & >=-1
}

#Vocabulary: {
	labels: [...#Label]
	rules: [...#AxisRule]
}

#DefaultAxisRules: [...#AxisRule] & [
	{axis: "kind", min: 0, max: 1},
	{axis: "impact", min: 0, max: 1},
	{axis: "area", min: 0, max: -1},
	{axis: "intake", min: 0, max: 1},
	{axis: "disposition", min: 0, max: 1},
	{axis: "bot", min: 0, max: -1},
]

#DefaultLabels: [...#Label] & [
	{
		token:       "bug"
		axis:        "kind"
		description: "Something does not match documented or reasonably expected behavior."
	},
	{
		token:       "enhancement"
		axis:        "kind"
		description: "A requested growth: new or extended behavior that is not a bug fix."
	},
	{
		token:       "documentation"
		axis:        "kind"
		description: "The work is documentation content (guides, examples, API docs)."
	},
	{
		token:       "question"
		axis:        "kind"
		description: "A request for information. Not a patch request."
	},
	{
		token:       "breaking"
		axis:        "impact"
		description: "Accepting this issue, or merging this pull request, requires existing callers or users to change."
	},
	{
		token:       "distribution"
		axis:        "area"
		description: "Packaging, install, release artifacts, or indexes (PyPI, conda, containers, version skew)."
	},
	{
		token:       "devex"
		axis:        "area"
		description: "Contributor and maintainer toolchain: tests, lint, CI, local env, repo automation, docs build."
	},
	{
		token:       "need-repro"
		axis:        "intake"
		description: "Not actionable until a reproduction, logs, or missing facts are supplied."
	},
	{
		token:       "help-wanted"
		axis:        "intake"
		githubName:  "help wanted"
		description: "Maintainers would take a well-formed contribution. The ticket is otherwise triaged."
	},
	{
		token:       "duplicate"
		axis:        "disposition"
		description: "Same request or report as another ticket."
	},
	{
		token:       "invalid"
		axis:        "disposition"
		description: "Not a ticket this tracker will consider: spam, off-topic, or not about this project."
	},
	{
		token:       "wontfix"
		axis:        "disposition"
		description: "In scope to understand, out of scope to do."
	},
	{
		token:       "dependencies"
		axis:        "bot"
		botOwned:    true
		appliesTo:   "pull-requests"
		description: "Reserved. Pull requests that update a dependency file. Humans must not apply this label."
	},
	{
		token:       "python"
		axis:        "bot"
		botOwned:    true
		appliesTo:   "pull-requests"
		description: "Reserved. Dependabot language stamp. Humans must not apply this label."
	},
]

#DefaultVocabulary: #Vocabulary & {
	labels: #DefaultLabels
	rules:  #DefaultAxisRules
}

#HumanToken: or([
	for l in #DefaultLabels if !l.botOwned {l.token},
])

#BotToken: or([
	for l in #DefaultLabels if l.botOwned {l.token},
])

#KindToken: or([
	for l in #DefaultLabels if l.axis == "kind" {l.token},
])

#ImpactToken: or([
	for l in #DefaultLabels if l.axis == "impact" {l.token},
])

#AreaToken: or([
	for l in #DefaultLabels if l.axis == "area" {l.token},
])

#IntakeToken: or([
	for l in #DefaultLabels if l.axis == "intake" {l.token},
])

#DispositionToken: or([
	for l in #DefaultLabels if l.axis == "disposition" {l.token},
])

// A ticket's labels as portable tokens. Extra profile tokens are allowed
// as strings; default tokens must obey axis cardinality.
#Assignment: {
	tokens: [...#Token]

	kind?:        #KindToken
	impact?:      #ImpactToken
	areas:        [...#AreaToken] | *[]
	intake?:      #IntakeToken
	disposition?: #DispositionToken
	bot:          [...#BotToken] | *[]
}

_examples: {
	tok: #Token & "need-repro"
	gh:  #Label & {
		token:       "help-wanted"
		axis:        "intake"
		githubName:  "help wanted"
		description: "Maintainers would take a well-formed contribution. The ticket is otherwise triaged."
	}
	vocab: #DefaultVocabulary
	bugfix: #Assignment & {
		tokens: ["bug", "need-repro"]
		kind:   "bug"
		intake: "need-repro"
	}
	breakingFeat: #Assignment & {
		tokens: ["enhancement", "breaking", "distribution"]
		kind:   "enhancement"
		impact: "breaking"
		areas: ["distribution"]
	}
}
