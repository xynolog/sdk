// refused: type '[String : Int]' does not conform to protocol 'Held'
import Xynolog

func counts(_ storage: MemorySessionStorage) -> StoragePersister<String, [String: Int]> {
  StoragePersister(storage: storage, storageKey: "counts")
}
