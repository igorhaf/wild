package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"anima-wilds/server/internal/lobby"
)

func main() {
	address := flag.String("addr", "127.0.0.1:0", "loopback listen address")
	readyFile := flag.String("ready-file", "", "optional JSON readiness file")
	logFile := flag.String("log-file", "", "optional process log file")
	shutdownToken := flag.String("shutdown-token", "", "optional local process shutdown token")
	flag.Parse()
	if *logFile != "" {
		file, err := os.OpenFile(*logFile, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0600)
		if err != nil {
			log.Fatal(err)
		}
		defer file.Close()
		log.SetOutput(file)
	}
	listener, err := lobby.Listen(*address)
	if err != nil {
		log.Fatal(err)
	}
	gameServer := lobby.NewServer(*shutdownToken)
	server := &http.Server{
		Handler:           gameServer.Handler(),
		ReadHeaderTimeout: 5 * time.Second,
		IdleTimeout:       30 * time.Second,
		MaxHeaderBytes:    4096,
	}
	stopCtx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	go gameServer.RunTicks(stopCtx)
	go func() {
		select {
		case <-gameServer.ShutdownRequested():
			stop()
		case <-stopCtx.Done():
		}
	}()
	go func() {
		<-stopCtx.Done()
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
		defer cancel()
		_ = server.Shutdown(shutdownCtx)
	}()
	addr := listener.Addr().String()
	ready := fmt.Sprintf("{\"ws_url\":%q}\n", "ws://"+addr+"/ws")
	if *readyFile != "" {
		if err := os.WriteFile(*readyFile, []byte(ready), 0600); err != nil {
			log.Fatal(err)
		}
		defer os.Remove(*readyFile)
	}
	fmt.Printf("READY ws_url=ws://%s/ws\n", addr)
	if err := server.Serve(listener); err != nil && err != http.ErrServerClosed {
		log.Fatal(err)
	}
}
