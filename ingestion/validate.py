MIN_ROWS = 900_000              # volume (hoje ~998 mil, a reconferir no arquivo novo)
MIN_NUTRIENT_COVERAGE = 0.70    # açúcar + sal + gordura por 100 g (hoje ~80,9%, a reconferir)
MAX_EMPTY_CODES = 0             # nenhum produto sem código de barras

REQUIRED_COLUMNS = [
    "code",
    "product_name",
    "categories_tags",
    "countries_tags",
    "nutriscore_score",
    "nutriscore_grade",
    "nutriments",
]

MIN_PRODUCTS_PER_CATEGORY = {
    "en:breads": 8_000,
    "en:yogurts": 5_000,
    "en:breakfast-cereals": 2_800,
    "en:milk-substitutes": 2_300,
}

def check_columns(con, path: str) -> None:
    pass


def check_volume(con, path: str) -> None:
    pass


def check_empty_codes(con, path: str) -> None:
    pass


def check_nutrient_coverage(con, path: str) -> None:
    pass


def check_categories(con, path: str) -> None:
    pass


def validate_file(path: str) -> None:
    pass


if __name__ == "__main__":
    validate_file("data/food_us.parquet")
