Feature: Offline Karate BDD Smoke (JSON Schema, Java Interop, and Embedded Loopback HTTP)

  Scenario: Validate JSON schema matching and Java runtime interop offline
    * def payload = { service: 'qa-11x', version: '2.1.4', active: true, tags: ['bdd', 'offline'] }
    * match payload == { service: '#string', version: '#regex [0-9]+\\.[0-9]+\\.[0-9]+', active: '#boolean', tags: '#[2] #string' }
    * def javaVersion = java.lang.System.getProperty('java.version')
    * assert javaVersion != null && javaVersion.length() > 0

  Scenario: Execute real HTTP GET against embedded Karate loopback mock under --network none
    * def server = karate.start({ mock: 'classpath:examples/test/mock_server.feature', port: 0 })
    * url 'http://127.0.0.1:' + server.port + '/health'
    * method get
    * status 200
    * match header X-QA-11X == 'offline-ok'
    * match response == { status: 'ok', runtime: 'karate-offline', code: 200 }
    * eval server.stop()
