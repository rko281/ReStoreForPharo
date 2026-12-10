Extension { #name : 'Dictionary' }

{ #category : '*SSW ReStore Write Barrier' }
Dictionary >> isDBImmutable: aBoolean proxy: aDBProxy [

	super isDBImmutable: aBoolean proxy: aDBProxy.
	self associationsDo: [ :each | self setAssociation: each isDBImmutable: aBoolean handler: aDBProxy]
]

{ #category : '*SSW ReStore Write Barrier' }
Dictionary >> setAssociation: anAssociation isDBImmutable: aBoolean handler: anObject [

	anAssociation isDBImmutable: aBoolean handler: anObject.

	anAssociation value ifNotNil: 
		[ :value | 
		(value isDBProxy not and: [(value isKindOf: Collection) and: [(value isKindOf: String) not]]) ifTrue: 
			[value isDBImmutable: aBoolean handler: anObject]]
]
