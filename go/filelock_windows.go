//go:build windows

package xynolog

import (
	"os"
	"syscall"
	"unsafe"
)

var lockFileEx = syscall.NewLazyDLL("kernel32.dll").NewProc("LockFileEx")

const lockfileExclusiveLock = 0x00000002

// lockFile takes an exclusive lock on f (LockFileEx), waiting until it is
// held. Closing f lets it go. The lock covers one byte far past anything the
// lock file holds, the byte every writer of the sign-in store locks; a program
// that locks the whole file holds it too
// (protocol/definitions/tables/sign_in_store/names.ml).
func lockFile(f *os.File) error {
	where := syscall.Overlapped{OffsetHigh: signInLockOffsetHigh}
	locked, _, err := lockFileEx.Call(f.Fd(), lockfileExclusiveLock, 0, 1, 0, uintptr(unsafe.Pointer(&where)))
	if locked == 0 {
		return err
	}
	return nil
}
