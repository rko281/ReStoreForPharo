Extension { #name : 'Dictionary' }

{ #category : '*SSW ReStore Write Barrier' }
Dictionary >> isDBImmutable: aBoolean proxy: aDBProxy [

	| spec immutableKeys immutableValues |

	self isDBImmutable: aBoolean handler: aDBProxy.

	spec := aDBProxy _collectionSpec.
	immutableKeys := spec keyClass isMutableDirectlyPersistedNonBaseClass.
	immutableValues := spec targetClass isMutableDirectlyPersistedNonBaseClass.

	self associationsDo: 
		[ :each | 
		each isDBImmutable: aBoolean handler: aDBProxy.
		immutableKeys ifTrue: [each key isDBImmutable: aBoolean handler: aDBProxy].
		spec isMultiValue 
			ifTrue: [each value isDBImmutable: aBoolean proxy: aDBProxy]
			ifFalse: [immutableValues ifTrue: [each value isDBImmutable: aBoolean handler: aDBProxy]]]
]
