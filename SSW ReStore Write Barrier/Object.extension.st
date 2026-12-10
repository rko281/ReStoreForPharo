Extension { #name : 'Object' }

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler [

	^self propertyAt: #dbImmutabilityHandler ifAbsent: [nil]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler: anObject [

	anObject isNil 
		ifTrue: [self removePropertyAt: #dbImmutabilityHandler ifAbsent: [ ] ]
		ifFalse: [self propertyAt: #dbImmutabilityHandler put: anObject]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean [

	self setIsReadOnlyObject: aBoolean
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean handler: anObject [

	self isDBImmutable: aBoolean.

	aBoolean
		ifTrue: [self dbImmutabilityHandler: anObject]
		ifFalse: [self dbImmutabilityHandler: nil]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean proxy: aDBProxy [

	self isDBImmutable: aBoolean handler: aDBProxy.

	(aDBProxy _reStore tableForClass: self class) ifNotNil: 
		[ :table || nestedObjects |
		nestedObjects := IdentitySet new.
		table dataFields do: 
			[ :each | 
			each accessor isInlined 
				ifTrue: [nestedObjects add: (each accessor shallowValueIn: self)]
				ifFalse: [(each targetClass isPersistentBaseClass not and: [each targetClass isDirectlyPersisted]) ifTrue: [nestedObjects add: (each accessor valueIn: self)]]].
		nestedObjects do:
			[ :inlinedObj | 
			inlinedObj isDBImmutable: aBoolean proxy: aDBProxy]]



]

{ #category : '*SSW ReStore Write Barrier' }
Object >> makeMutableAndMarkDirty [

	self isImmutable ifTrue: [self dbImmutabilityHandler ifNotNil: [ :handler | handler _makeMutableAndMarkDirty: self]]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> modificationForbiddenFor: selector index: index value: value [

	self makeMutableAndMarkDirty.
	^self isImmutable
		ifTrue: [ super modificationForbiddenFor: selector index: index value: value ]
		ifFalse: [ self perform: selector withArguments: { index. value } ]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> whileMutableDo: aNiladicBlock [ 
	"Evaluate and answer the result of the <niladicBlock> argument while the receiver is 
	temporarily made mutable."

	^self isImmutable 
		ifTrue: 
			[self isImmutable: false.
			aNiladicBlock ensure: [self isImmutable: true]]
		ifFalse: [aNiladicBlock value]
]
