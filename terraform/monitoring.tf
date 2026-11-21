resource "datadog_synthetics_test" "app_http_test" {
  type      = "api"
  subtype   = "http"
  name      = "DevOps Project 77 - HTTP Check"
  message   = "Приложение недоступно! @all"
  locations = ["aws:eu-west-1"] 
  status    = "live"
  tags      = ["env:devops-project-77", "app:whoami"]

  request_definition {
    method = "GET"
    url    = "https://project77.techease.ru/"
  }

  request_headers = {
    "User-Agent" = "Datadog Synthetics"
  }

  assertion {
    type     = "statusCode"
    operator = "is"
    target   = "200"
  }

  options_list {
    tick_every = 60 
    retry {
      count    = 2
      interval = 300
    }
  }
}