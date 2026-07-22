package storage

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"os"
	"path/filepath"
)

// LocalStorage saves files to a local directory on the server's disk.
// Same pattern as the users module's LocalStorage (avatar/cover) — a
// stand-in until real object storage (S3/MinIO) is wired up.
type LocalStorage struct {
	rootDir string
}

func NewLocalStorage(rootDir string) *LocalStorage {
	return &LocalStorage{rootDir: rootDir}
}

// Save writes data to rootDir/bucket/<random-name>.<ext> and returns
// everything needed to insert a shared.files row.
func (s *LocalStorage) Save(bucket string, data []byte, ext string) (objectKey string, sizeBytes int64, checksumSHA256 string, err error) {
	dir := filepath.Join(s.rootDir, bucket)
	if err = os.MkdirAll(dir, 0o755); err != nil {
		return "", 0, "", err
	}

	name := randomFilename() + ext
	fullPath := filepath.Join(dir, name)
	if err = os.WriteFile(fullPath, data, 0o644); err != nil {
		return "", 0, "", err
	}

	sum := sha256.Sum256(data)
	return name, int64(len(data)), hex.EncodeToString(sum[:]), nil
}

func randomFilename() string {
	b := make([]byte, 16)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}
