package main

import (
	"fmt"
	"log"
	"time"
)

func main() {
	log.Println("🚀 NIBLAN Worker started")
	for {
		fmt.Println("Processing background jobs...")
		time.Sleep(30 * time.Second)
	}
}
