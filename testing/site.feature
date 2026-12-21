Feature: The agent answers, its dashboard opens, and its test alerts are raised
  As the owner of the monitoring agent
  I want its console page, its dashboard, a chart and its alerts to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The agent has no accounts: its dashboard is opened without signing in. It passes on an agent built with --install
  # (the test settings of the step pack: the node webship-node and its three test alerts).

  @critical
  Scenario: The agent answers with its console page
    Given I am on the agent console
    Then the agent console should show the node "webship-node"
    When I skip the sign-in
    Then the menu should offer "Alerts"

  Scenario: The agent is not claimed
    Then the agent should not be claimed

  Scenario: A chart shows data
    Given I am on the dashboard
    When I jump to the chart "system.uptime"
    Then the chart "System Uptime" should show data

  Scenario: The test alerts are raised, and the clear one is not
    Given I am on the dashboard
    When I open "Alerts" from the menu
    Then the alert "webship_test_raised" should be raised as "warning"
    And the alert "webship_test_critical" should be raised as "critical"
    And the alert "webship_test_clear" should not be raised
