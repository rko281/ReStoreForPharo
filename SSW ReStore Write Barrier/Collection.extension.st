Extension { #name : 'Collection' }

{ #category : '*SSW ReStore Write Barrier' }
Collection >> isDBImmutable: aBoolean proxy: aDBProxy [

	self isDBImmutable: aBoolean handler: aDBProxy.

	aDBProxy _targetClass isMutableDirectlyPersistedNonBaseClass ifTrue: 
		[self do: [ :obj | obj isDBImmutable: aBoolean handler: aDBProxy]]
]
