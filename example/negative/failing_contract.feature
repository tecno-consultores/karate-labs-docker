Feature: Negative Contract Fixture (Must Fail)

  Scenario: Deliberately mismatched HTTP status assertion must fail Maven build
    * match 200 == 404
