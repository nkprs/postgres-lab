package practice

import (
	"context"
	"database/sql"
	"errors"
	"os"
	"testing"
	"time"
)

func fixture(t *testing.T) (context.Context, *Store) {
	t.Helper()
	dsn := os.Getenv("PRACTICE_DSN")
	if dsn == "" {
		t.Skip("Укажите PRACTICE_DSN для учебной базы")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	t.Cleanup(cancel)
	s, err := Open(ctx, dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(s.Close)
	var valid bool
	if err = s.DB.QueryRowContext(ctx, "SELECT current_database()='practice' AND current_user='student'").Scan(&valid); err != nil || !valid {
		t.Fatal("Проверьте учебную базу", err)
	}
	return ctx, s
}

func TestConnections(t *testing.T) { fixture(t) }

func TestOrderByID(t *testing.T) {
	ctx, s := fixture(t)
	for _, id := range []int64{1, 3, -1} {
		o, err := s.OrderByID(ctx, id)
		if errors.Is(err, ErrTODO) {
			t.Skip(err)
		}
		if id < 0 {
			if !errors.Is(err, sql.ErrNoRows) {
				t.Fatal(err)
			}
			continue
		}
		if err != nil || o.ID != id || o.PaidAt.Valid != (id == 3) || o.TotalKopecks <= 0 {
			t.Fatal(o, err)
		}
	}
}

func TestLoad(t *testing.T) {
	ctx, s := fixture(t)
	orders, err := s.Load(ctx, []int64{1, 2, 2, 99999999})
	if errors.Is(err, ErrTODO) {
		t.Skip(err)
	}
	if err != nil || len(orders) != 2 || orders[0].ID != 1 || orders[1].ID != 2 || len(orders[0].Items) != 2 || len(orders[1].Items) != 3 {
		t.Fatal(orders, err)
	}
}
func TestReserve(t *testing.T) {
	t.Skip("SQL-11-003 — Ровно один true, остаток 0, откат при ошибке, тест с -race и таймаутом.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
func TestWait(t *testing.T) {
	t.Skip("SQL-11-004 — Различите отмену и успешное завершение, докажите возврат ёмкости и ограничьте ожидание теста.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
func TestSaturate(t *testing.T) {
	t.Skip("SQL-11-005 — Зафиксируйте DB.Stats до, во время и после, WaitCount и WaitDuration, отличите Connection Leak от медленной БД.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
func TestRetry(t *testing.T) {
	t.Skip("SQL-11-006 — Повторяется вся транзакция не более трёх раз с учётом отмены. Иная ошибка возвращается сразу, внешние эффекты не дублируются.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
func TestImport(t *testing.T) {
	t.Skip("SQL-11-007 — Сверьте количество и сумму id, проверьте атомарность при дубле в середине, сравните память и время.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
func TestBench(t *testing.T) {
	t.Skip("SQL-11-008 — После прогрева дайте throughput, p50, p95, ошибки и ожидание пула за три серии по 10 с. Проверьте равенство данных и отсутствие утечек.")
	ctx, s := fixture(t)
	_ = ctx
	_ = s
}
