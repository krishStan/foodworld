package menu

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type Repository struct {
	db *pgxpool.Pool
}

func NewRepository(db *pgxpool.Pool) *Repository {
	return &Repository{db: db}
}

func (r *Repository) ListDishes(ctx context.Context) ([]Dish, error) {
	rows, err := r.db.Query(ctx, `SELECT id, name, price_paise FROM dishes ORDER BY id`)
	if err != nil {
		return nil, fmt.Errorf("query dishes: %w", err)
	}

	dishes, err := pgx.CollectRows(rows, pgx.RowToStructByName[Dish])
	if err != nil {
		return nil, fmt.Errorf("read dishes: %w", err)
	}
	return dishes, nil
}
