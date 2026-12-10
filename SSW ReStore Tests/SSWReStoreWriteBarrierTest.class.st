Class {
	#name : 'SSWReStoreWriteBarrierTest',
	#superclass : 'SSWReStoreAbstractQueryTest',
	#category : 'SSW ReStore Tests',
	#package : 'SSW ReStore Tests'
}

{ #category : 'running' }
SSWReStoreWriteBarrierTest >> createTestData [

	super createTestData.

	reStore evaluateAsTransaction: [self john address: (SimpleAddress new postcode: 'J1 1JJ')]
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testFetchedAndSwappedObjectsAreDirty [

	"Verify objects recovered via a DNU are marked dirty on swap"

	| address proxy |

	reStore simulateReconnect.

	address := self john address.
	self assert: address isDBProxy.
	self assert: address _proxiedObject isNil.
	self deny: address _isDirty.

	self assert: address postcode equals: 'J1 1JJ'.
	self deny: address isDBProxy.
	proxy := address _dbProxyIn: reStore.
	self assert: proxy _isSwapped.
	self assert: proxy _isDirty.

	"Verify the swap state is preserved but the dirty state is cleared following a transaction"
	reStore evaluateAsTransaction: [].
	self assert: proxy _isSwapped.
	self deny: proxy _isDirty
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testNonPersistentObjectImmutability [

	"Ensure non persistent objects have standard immutability respected"

	| person |

	person := SimplePerson new firstName: 'John'.
	person isImmutable: true.
	self should: [person firstName: 'Dave'] raise: ModificationForbidden.
	self assert: person firstName equals: 'John'
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testQueriedObjectsAreDirty [

	"Verify objects recovered via a query (i.e. proxied but with the actual object already in place) are marked dirty on swap"

	| john proxy |

	reStore simulateReconnect.

	john := self john.
	self assert: john isDBProxy.
	self deny: john _proxiedObject isNil.
	self deny: john _isDirty.

	self assert: john firstName equals: 'John'.
	self deny: john isDBProxy.
	proxy := john _dbProxyIn: reStore.
	self assert: proxy _isSwapped.
	self assert: proxy _isDirty.

	"Verify the swap state is preserved but the dirty state is cleared following a transaction"
	reStore evaluateAsTransaction: [].
	self assert: proxy _isSwapped.
	self deny: proxy _isDirty
]

{ #category : 'tests' }
SSWReStoreWriteBarrierTest >> testUnstoreWriteBarrier [

	"Ensure unstored objects are left mutable and their proxy holds an appropriate SSWDBDeletedObject"

	| john address postcode johnProxy addressProxy |

	john := self john.
	address := john address.
	postcode := address postcode.
	johnProxy := john _dbProxyIn: reStore.
	addressProxy := address _dbProxyIn: reStore.

	self assert: john isImmutable.
	self assert: address isImmutable.

	self assert: john unstore.

	self deny: john isPersistent.
	self deny: address isPersistent.
	self deny: john isImmutable.
	self deny: address isImmutable.
	self deny: (reStore transaction swappedProxiesMap includesKey: john).
	self deny: (reStore transaction swappedProxiesMap includesKey: address). 

	self assert: johnProxy _proxiedObject class equals: SSWDBDeletedObject.
	self assert: johnProxy _proxiedObject deletedObjectClass equals: john class.
	self assert: johnProxy _proxiedObject _id equals: johnProxy _id.
	self assert: addressProxy _proxiedObject class equals: SSWDBDeletedObject.
	self assert: addressProxy _proxiedObject _id equals: addressProxy _id.

	self assert: john address identicalTo: address.
	self assert: address postcode equals: postcode
]
