Feature: Product Registration and Upload
  As an admin
  I want to register new products with images
  So that I can display them on the website

  Background:
    Given the product API is available

  Scenario: Successfully upload a new product
    When I submit the product payload with the following data:
      | name               | description                | price | offer     |
      | Cucumber Face Wash | Refreshing daily face wash | 1200  | 5% OFF    |
    Then the product should be inserted successfully
    And the product response should contain the name "Cucumber Face Wash"

  Scenario: Fail to upload a product with missing required fields
    When I submit the product payload with the following data:
      | name               | description                | price | offer     |
      |                    |                            | -100  |           |
    Then the product registration should fail with validation errors
