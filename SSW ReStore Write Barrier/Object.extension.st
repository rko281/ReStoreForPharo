Extension { #name : 'Object' }

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler [

	^self propertyAt: #dbImmutabilityHandler ifAbsent: [self _dbProxyIfNone: [ nil ]]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler: aDBProxy [

	"Don't bother storing the receiver's own proxy - see corresponding accessor"
	aDBProxy _proxiedObject == self ifFalse: [self propertyAt: #dbImmutabilityHandler put: aDBProxy]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean handler: aDBProxy [

	self isImmutable: aBoolean.
	aBoolean
		ifTrue: [self dbImmutabilityHandler: aDBProxy]
		ifFalse: [self removeDBImmutabilityHandler]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean proxy: aDBProxy [

	"Set immutability and handling on the receiver any any inlined or directly-persisted components"

	self isDBImmutable: aBoolean handler: aDBProxy.

	(aDBProxy _reStore tableForClass: self class) 
	ifNil: 
		[self error: 'unexpected write barrier situation']
	ifNotNil: 
		[ :table || inlined |
		inlined := IdentitySet new.
		table dataFields do: 
			[ :each | 
			each accessor isInlined 
				ifTrue: [inlined add: (each accessor shallowValueIn: self)]
				ifFalse: [each targetClass isMutableDirectlyPersistedNonBaseClass ifTrue: [(each accessor valueIn: self) isDBImmutable: aBoolean handler: aDBProxy]]].
		inlined do: [ :inlinedObj | inlinedObj isDBImmutable: aBoolean proxy: aDBProxy "<- to handle further levels of inlining"]]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> modificationForbiddenFor: selector index: index value: value [

	self dbImmutabilityHandler 
	ifNil: 
		[ super modificationForbiddenFor: selector index: index value: value ]
	ifNotNil: 
		[ :handler | 
		handler _makeMutableAndMarkDirty.
		self perform: selector withArguments: { index. value }]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> removeDBImmutabilityHandler [

	self removePropertyAt: #dbImmutabilityHandler ifAbsent: []
]
