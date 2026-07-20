package storage

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"os"
	"path/filepath"
)

// LocalStorage saves files to a local directory on the server's disk.
// This is a stand-in until real object storage (S3/MinIO) is wired up —
// swap it out later by writing another type with the same Save method
// signature; nothing in application/handler needs to change, they only
// depend on application.FileStorage.
type LocalStorage struct {
	rootDir string
}

// NewLocalStorage builds a LocalStorage. rootDir is where files get
// written on disk (e.g. "./uploads", from UPLOADS_DIR env).
func NewLocalStorage(rootDir string) *LocalStorage {
	return &LocalStorage{rootDir: rootDir}
}

// Save writes data to rootDir/bucket/<random-name>.<ext> and returns
// everything needed to insert a shared.files row. bucket is just a
// subfolder name (e.g. "avatars", "covers") — kept for symmetry with
// shared.files.bucket; when you migrate to S3 later, bucket becomes a
// real S3 bucket (or prefix).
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
