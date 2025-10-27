## API Usage

See the `examples/example_usage.py` script for a complete demonstration of how to use the API.

### Creating an Account

```python
import requests

account_request = {
    "type": "checking",  # or "savings"
    "initial_balance": 1000.00
}

response = requests.post(
    "http://localhost:8081/accounts",
    json=account_request
)
account = response.json()
account_id = account["account_id"]
```

### Crediting an Account

```python
credit_request = {
    "amount": 500.00
}

response = requests.post(
    f"http://localhost:8081/accounts/{account_id}/credit",
    json=credit_request
)
updated_account = response.json()
```

### Debiting an Account

```python
debit_request = {
    "amount": 200.00
}

response = requests.post(
    f"http://localhost:8081/accounts/{account_id}/debit",
    json=debit_request
)
updated_account = response.json()
```

## Docker Hub Deployment

This repository is set up to build and publish Docker images to Docker Hub.

1. Set your Docker Hub username in the Makefile:

```makefile
IMAGE_NAME := your-dockerhub-username/accounts
```

2. Build and push the image:

```bash
make publish
```

## Using with Kong API Gateway

This service is designed to be used with Kong API Gateway for demonstrations. Once deployed, you can:

1. Register the service with Kong
2. Set up routes
3. Apply plugins like rate limiting, authentication, etc.
4. Monitor API traffic

## License

MIT# Accounts Service

A simple RESTful API service for managing bank accounts, designed as a demonstration for Kong API Gateway tooling.

## Features

- Create checking and savings accounts
- Retrieve account details
- List all accounts
- Credit (deposit) funds to accounts
- Debit (withdraw) funds from accounts
- Health check endpoints
- Proper error handling

## Project Structure

```
.
├── accounts/              # Main package
│   ├── __init__.py
│   ├── api/               # API modules
│   │   ├── __init__.py
│   │   ├── models.py      # Pydantic models
│   │   └── routes.py      # Route definitions
│   ├── services/          # Business logic
│   │   ├── __init__.py
│   │   └── account.py     # Account operations
│   └── main.py            # App entry point
├── examples/              # Example scripts
│   └── example_usage.py   # Demo script
├── tests/                 # Test directory
│   ├── __init__.py
│   ├── conftest.py        # Test fixtures
│   └── test_api.py        # API tests
├── Dockerfile             # Docker configuration
├── docker-compose.yaml    # Docker Compose setup
├── Makefile               # Build automation
├── pyproject.toml         # Poetry config
└── README.md              # This file
```

## Development Setup

### Prerequisites

- Python 3.11+
- Poetry (Python package manager)
- Docker & Docker Compose (for containerization)

### Local Development

1. Install dependencies:

```bash
make setup
```

2. Run the service locally:

```bash
make run
```

3. Run tests:

```bash
make test
```

4. Lint code:

```bash
make lint
```

### Docker Development

1. Build the Docker image:

```bash
make docker-build
```

2. Run with Docker Compose:

```bash
make docker-compose-up
```

3. Stop Docker Compose services:

```bash
make docker-compose-down
```

## API Endpoints

- `GET /health` - Health check
- `GET /accounts` - List all accounts
- `POST /accounts` - Create a new account
- `GET /accounts/{account_id}` - Get account details
- `POST /accounts/{account_id}/debit` - Withdraw from account
- `POST /accounts/{account_id}/credit` - Deposit to account


## Test API endpoints locally
https://github.com/KongHQ-CX/accounts-service

### Health check
``` bash
curl -X GET http://localhost:8081/health| jq
```
`o/p`
	"Accounts API is running"


### CREATING AN ACCOUNT:

``` bash
curl -iX POST http://localhost:8081/accounts \
-H "Content-Type: application/json" \
-d '{"type": "checking", "initial_balance": "1000.00"}'
```
`o/p`

HTTP/1.1 201 Created
date: Fri, 19 Sep 2025 04:56:26 GMT
server: uvicorn
content-length: 88
content-type: application/json

```json 
{"account_id":"84712750-5c94-43a9-bd6f-b309960aa9d5","type":"checking","balance":1000.0}% 
```

``` bash

curl -iX POST http://localhost:8081/accounts \
-H "Content-Type: application/json" \
-d '{"type": "savings", "initial_balance": "1000.00"}'

```
`o/p`
HTTP/1.1 201 Created
date: Fri, 19 Sep 2025 04:57:03 GMT
server: uvicorn
content-length: 87
content-type: application/json
```json 
{"account_id":"45eb7e76-1a5d-4c5d-8e4f-142ac5794343","type":"savings","balance":1000.0}%
```


### Get accounts:

``` bash
curl -X GET http://localhost:8081/accounts| jq
```

`o/p`
```json 
[
    {
    "account_id": "84712750-5c94-43a9-bd6f-b309960aa9d5",
    "type": "checking",
    "balance": 1000.0
    },
    {
    "account_id": "45eb7e76-1a5d-4c5d-8e4f-142ac5794343",
    "type": "savings",
    "balance": 1000.0
    }
]
```

### Get specific account

``` bash
curl -X GET http://localhost:8081/accounts/84712750-5c94-43a9-bd6f-b309960aa9d5| jq
```
	`o/p`
    HTTP/1.1 200 OK
    date: Fri, 19 Sep 2025 06:22:47 GMT
    server: uvicorn
    content-length: 87
    content-type: application/json

``` json
    {"account_id":"84712750-5c94-43a9-bd6f-b309960aa9d5","type":"checking","balance":900.0}%   
```

### Crediting an account 

```bash

curl -iX POST http://localhost:8081/accounts/84712750-5c94-43a9-bd6f-b309960aa9d5/credit \
-H "Content-Type: application/json" \
-d '{"amount": "500"}'


curl -X GET http://localhost:8081/accounts/84712750-5c94-43a9-bd6f-b309960aa9d5| jq
```

`o/p`
```json
{
"account_id": "84712750-5c94-43a9-bd6f-b309960aa9d5",
"type": "checking",
"balance": 1500.0
}
```


### Debiting an account:

```bash
curl -iX POST http://localhost:8081/accounts/84712750-5c94-43a9-bd6f-b309960aa9d5/debit \
-H "Content-Type: application/json" \
-d '{"amount": "600"}'
```

    `o/p`
    HTTP/1.1 200 OK
    date: Fri, 19 Sep 2025 06:45:35 GMT
    server: uvicorn
    content-length: 87
    content-type: application/json

```json
{"account_id":"84712750-5c94-43a9-bd6f-b309960aa9d5","type":"checking","balance":300.0}%
```

#### check
``` bash
curl -X GET http://localhost:8081/accounts/84712750-5c94-43a9-bd6f-b309960aa9d5| jq
```

``` json
    {
		  "account_id": "84712750-5c94-43a9-bd6f-b309960aa9d5",
		  "type": "checking",
		  "balance": 900.0
		}
```


### savings account: 45eb7e76-1a5d-4c5d-8e4f-142ac5794343

####	Crediting an account

``` bash
	 curl -iX POST http://localhost:8081/accounts/45eb7e76-1a5d-4c5d-8e4f-142ac5794343/credit \
	  -H "Content-Type: application/json" \
	  -d '{"amount": "500"}'
```
	  o/p
	  HTTP/1.1 200 OK
		date: Fri, 19 Sep 2025 06:52:55 GMT
		server: uvicorn
		content-length: 87
		content-type: application/json
``` json 
		{"account_id":"45eb7e76-1a5d-4c5d-8e4f-142ac5794343","type":"savings","balance":1600.0}% 
```

####  check:
``` json
curl -X GET http://localhost:8081/accounts/45eb7e76-1a5d-4c5d-8e4f-142ac5794343| jq
``` 

```json
  {
	  "account_id": "45eb7e76-1a5d-4c5d-8e4f-142ac5794343",
	  "type": "savings",
	  "balance": 1500.0
			}
```
		

## Debiting an account
```bash
curl -iX POST http://localhost:8081/accounts/45eb7e76-1a5d-4c5d-8e4f-142ac5794343/debit \
	  -H "Content-Type: application/json" \
	  -d '{"amount": "400"}'
```

	  	o/p
``` bash
curl -X GET http://localhost:8081/accounts/45eb7e76-1a5d-4c5d-8e4f-142ac5794343| jq
``` 
``` json 
	  	{
			  "account_id": "45eb7e76-1a5d-4c5d-8e4f-142ac5794343",
			  "type": "savings",
			  "balance": 1100.0
			}
```


