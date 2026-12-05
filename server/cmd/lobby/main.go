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
	flag.Parse()
	listener, err := lobby.Listen(*address)
	if err != nil {
		log.Fatal(err)
	}
	gameServer := lobby.NewServer()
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
		<-stopCtx.Done()
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
		defer cancel()
		_ = server.Shutdown(shutdownCtx)
	}()
	addr := listener.Addr().String()
	fmt.Printf("READY ws_url=ws://%s/ws\n", addr)
	if err := server.Serve(listener); err != nil && err != http.ErrServerClosed {
		log.Fatal(err)
	}
}
