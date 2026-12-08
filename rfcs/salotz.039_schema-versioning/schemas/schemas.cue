package schemas

// salotz.039_schema-versioning — document / API resource version strings.
// Prose: ../README.md
//
// Product B.R.G is RFC 002. CUE/Go module majors are not this type.

_groupPattern: "[a-z][a-z0-9]*([.-][a-z0-9]+)*"

_majorPattern: "[1-9][0-9]*"

_iterPattern: "[1-9][0-9]*"

_stablePattern: "v\(_majorPattern)"

_alphaPattern: "v\(_majorPattern)alpha\(_iterPattern)"

_betaPattern: "v\(_majorPattern)beta\(_iterPattern)"

_generationPattern: "(\(_stablePattern)|\(_alphaPattern)|\(_betaPattern))"

#Group: string & =~"^\(_groupPattern)$"

#Generation: string & =~"^\(_generationPattern)$"

#StableGeneration: string & =~"^\(_stablePattern)$"

#AlphaGeneration: string & =~"^\(_alphaPattern)$"

#BetaGeneration: string & =~"^\(_betaPattern)$"

#ChannelNames: ["alpha", "beta", "stable"]

#Channel: or(#ChannelNames)

#Major: int & >=1

#Iteration: int & >=1

// Wire form: group/generation (wumpus/v1alpha1, yerk/v1, apps/v1).
#APIVersion: string & =~"^\(_groupPattern)/\(_generationPattern)$"

// Decomposed form. apiVersion unifies with #APIVersion.
#APIVersionStruct: {
	group:      #Group
	major:      #Major
	channel:    #Channel
	generation: #Generation
	apiVersion: #APIVersion

	if channel == "stable" {
		generation: "v\(major)"
		apiVersion: "\(group)/v\(major)"
	}
	if channel == "alpha" {
		iteration:  #Iteration
		generation: "v\(major)alpha\(iteration)"
		apiVersion: "\(group)/v\(major)alpha\(iteration)"
	}
	if channel == "beta" {
		iteration:  #Iteration
		generation: "v\(major)beta\(iteration)"
		apiVersion: "\(group)/v\(major)beta\(iteration)"
	}
}

_examples: {
	wumpusAlpha:  #APIVersion & "wumpus/v1alpha1"
	wumpusBeta:   #APIVersion & "wumpus/v1beta1"
	wumpusStable: #APIVersion & "wumpus/v1"
	yerkAlpha:    #APIVersion & "yerk/v1alpha1"
	apps:         #APIVersion & "apps/v1"
	k8sGroup:     #APIVersion & "networking.k8s.io/v1"
	alphaStruct: #APIVersionStruct & {
		group:     "wumpus"
		major:     1
		channel:   "alpha"
		iteration: 1
	}
	stableStruct: #APIVersionStruct & {
		group:   "yerk"
		major:   1
		channel: "stable"
	}
}
