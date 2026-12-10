Extension { #name : 'Collection' }

{ #category : '*SSW ReStore Write Barrier' }
Collection >> isDBImmutable: aBoolean proxy: aDBProxy [
	
	| cls |

	self isDBImmutable: aBoolean handler: aDBProxy.

	(self isEmpty not and: [(cls := aDBProxy _targetClass) isPersistentBaseClass not and: [cls isDirectlyPersisted]]) ifTrue:
		[self do:
			[ :objOrNil | 
			objOrNil ifNotNil: 
				[ :obj |
				obj isDBImmutable: aBoolean handler: aDBProxy]]]
]
