package practice

import (
	"context"
	"database/sql"
	"errors"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
)

type Store struct {
	DB   *sql.DB
	Pool *pgxpool.Pool
}

func Open(ctx context.Context, dsn string) (*Store, error) {
	db, err := sql.Open("pgx", dsn)
	if err != nil {
		return nil, err
	}
	db.SetMaxOpenConns(4)
	db.SetMaxIdleConns(2)
	db.SetConnMaxLifetime(10 * time.Minute)
	db.SetConnMaxIdleTime(time.Minute)
	cfg, err := pgxpool.ParseConfig(dsn)
	if err != nil {
		db.Close()
		return nil, err
	}
	cfg.MaxConns = 4
	pool, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		db.Close()
		return nil, err
	}
	s := &Store{db, pool}
	if err = db.PingContext(ctx); err == nil {
		err = pool.Ping(ctx)
	}
	if err != nil {
		s.Close()
		return nil, err
	}
	return s, nil
}

func (s *Store) Close() { s.Pool.Close(); s.DB.Close() }

type Order struct {
	ID, TotalKopecks int64
	PaidAt           sql.NullTime
	Items            []Item
}
type Item struct{ ID, ProductID, Quantity int64 }
type Report struct {
	Calls, Failures int64
	P50, P95        time.Duration
}

var ErrTODO = errors.New("реализуйте учебную функцию")

func (s *Store) OrderByID(ctx context.Context, id int64) (Order, error)     { return Order{}, ErrTODO }
func (s *Store) Load(ctx context.Context, ids []int64) ([]Order, error)     { return nil, ErrTODO }
func (s *Store) Reserve(ctx context.Context, code string) (bool, error)     { return false, ErrTODO }
func (s *Store) Wait(ctx context.Context) error                             { return ErrTODO }
func (s *Store) Saturate(ctx context.Context) ([]sql.DBStats, error)        { return nil, ErrTODO }
func (s *Store) Retry(ctx context.Context, fn func(*sql.Tx) error) error    { return ErrTODO }
func (s *Store) Import(ctx context.Context, mode string, ids []int64) error { return ErrTODO }
func (s *Store) Bench(ctx context.Context, driver string, workers int) (Report, error) {
	return Report{}, ErrTODO
}
