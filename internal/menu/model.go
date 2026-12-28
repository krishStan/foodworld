package menu

type Dish struct {
	ID         int64  `db:"id" json:"id"`
	Name       string `db:"name" json:"name"`
	PricePaise int64  `db:"price_paise" json:"price_paise"`
}
