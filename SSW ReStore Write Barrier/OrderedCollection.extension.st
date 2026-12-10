Extension { #name : 'OrderedCollection' }

{ #category : '*SSW ReStore Write Barrier' }
OrderedCollection >> isDBImmutable: aBoolean proxy: aDBProxy [

	super isDBImmutable: aBoolean proxy: aDBProxy.
	array isDBImmutable: aBoolean handler: aDBProxy 
]
