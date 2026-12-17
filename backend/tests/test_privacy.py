import unittest

from app.main import app


class PrivacyBoundaryTests(unittest.TestCase):
    def test_api_exposes_only_the_health_endpoint(self) -> None:
        api_paths = {
            route.path
            for route in app.routes
            if route.path.startswith("/api/")
        }
        self.assertEqual(api_paths, {"/api/v1/health"})


if __name__ == "__main__":
    unittest.main()
