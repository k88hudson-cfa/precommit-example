import pytest
from model.core import model_function


def test_model_function_with_number():
    assert model_function(3) == 6


@pytest.mark.parametrize(
    "n,expected",
    [
        (0, 0),
        (-2, -4),
        (2, 4),
    ],
)
def test_model_function_parametrized(n, expected):
    assert model_function(n) == expected
