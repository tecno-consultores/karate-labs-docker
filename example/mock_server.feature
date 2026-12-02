@ignore
Feature: Embedded Loopback Mock Server for Offline Karate Smoke

  Scenario: pathMatches('/health') && methodIs('get')
    * def responseStatus = 200
    * def responseHeaders = { 'Content-Type': 'application/json', 'X-QA-11X': 'offline-ok' }
    * def response = { status: 'ok', runtime: 'karate-offline', code: 200 }
