# BAN6800 – Supply Chain Optimization and Late-Delivery Risk Analytics

## Project Overview

This project develops a predictive supply chain analytics and decision-support application using the **DataCo Smart Supply Chain dataset** as a public proxy for the proposed Shell Petrochemicals use case.

The solution uses machine learning to estimate the probability of late delivery at order-item level. It combines data preparation, predictive modelling, model validation, explainability, operational group analysis, an interactive dashboard, and a REST API.

**Important:** DataCo is a public dataset and is not Shell Petrochemicals' internal operational data. The application is an academic proof of concept, not a production deployment at Shell. Proposed business improvement targets are objectives rather than measured outcomes.

## Project Objectives

- Analyse historical supply chain and order-delivery information.
- Develop a machine learning model to predict late-delivery risk.
- Evaluate model performance using appropriate classification metrics.
- Explain model predictions using SHAP.
- Examine model performance across selected operational groups.
- Communicate analytical findings through an interactive dashboard.
- Expose model predictions through a FastAPI REST API.
- Package the dashboard and API using Docker and Docker Compose.

## Technology Stack

| Component | Technology |
|---|---|
| Programming language | Python |
| Data processing | Pandas, NumPy |
| Machine learning | XGBoost, Scikit-learn |
| Model explainability | SHAP |
| Dashboard | Streamlit |
| Visualisation | Plotly |
| API development | FastAPI, Uvicorn |
| Model persistence | Joblib |
| Containerisation | Docker |
| Service orchestration | Docker Compose |
| Version control | Git and GitHub |
| Automated testing | Pytest, GitHub Actions |

## System Architecture

The application consists of two containerised services built from the project Dockerfile.

```mermaid
flowchart TD
    A[DataCo Smart Supply Chain Dataset] --> B[Data Preparation and Validation]
    B --> C[Feature Engineering and Model Training]
    C --> D[Trained XGBoost Model]
    D --> E[Model Bundle]
    E --> F[FastAPI Prediction Service]
    E --> G[Streamlit Dashboard]
    H[User] --> G
    H --> F
    F --> I[Prediction Probability and Risk Flag]
    G --> J[Model Performance and SHAP Insights]
    K[Docker Compose] --> F
    K --> G
```

Docker Compose manages the two services:

| Service | Application | Local address |
|---|---|---|
| API | FastAPI | http://localhost:8000 |
| Dashboard | Streamlit | http://localhost:8501 |

The API and dashboard run as separate services. Both use the project's saved model and supporting report artifacts.

## Repository Structure

```text
BAN6800-Supply-Chain-Optimization/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── models/
│   └── model_bundle.joblib
│
├── reports/
│   ├── model_validation_metrics.json
│   ├── fairness_summary.csv
│   ├── fairness_metrics_report.md
│   ├── shap_global_importance.csv
│   ├── shap_local_explanation.csv
│   ├── feature_ablation.csv
│   ├── model_comparison_validation.csv
│   └── Other supporting reports
│
├── api.py
├── app.py
├── pipeline.py
├── bias_audit.py
├── gx_validate.py
├── dataco_pipeline_dag.py
├── test_pipeline.py
├── requirements.txt
├── Dockerfile
├── docker-compose.yml
├── model_card.md
└── README.md
```

Additional project artifacts and supporting documentation are maintained in the repository.

## Model Development and Validation

The project uses an XGBoost classifier to estimate the likelihood of late delivery.

The target variable is `Late_delivery_risk`, represented in the model pipeline as `late_delivery`.

The modelling workflow includes:

1. Data cleaning and preparation.
2. Feature selection and preprocessing.
3. Chronological training, validation and test splitting.
4. Model training and comparison.
5. Classification threshold selection.
6. Model evaluation.
7. SHAP-based explainability.
8. Operational group performance analysis.

### Final Model Evaluation

The reported test-set results are:

| Metric | Result |
|---|---:|
| Accuracy | 65.85% |
| Precision | 65.87% |
| Recall | 83.79% |
| F1-score | 73.76% |
| ROC-AUC | 0.7789 |
| PR-AUC | 0.8582 |
| Brier score | 0.1745 |

The selected classification threshold is 0.40.

These results describe performance on the project's held-out test data. They should not be interpreted as evidence of performance on Shell's internal operations.

## Dashboard Features

The Streamlit dashboard provides an interactive interface for exploring the project's analytical outputs.

Its main sections include:

- **Overview:** Model performance and project summary.
- **Prediction Explorer:** Exploration of late-delivery risk predictions.
- **Explainability:** SHAP-based model interpretation.
- **Operational Fairness:** Performance and representation analysis across selected operational groups.
- **Model Insights:** Feature importance, model comparison and feature ablation.
- **Limitations and Governance:** Model limitations and responsible-use considerations.

## REST API

The FastAPI application exposes the trained model through HTTP endpoints.

### Available endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Check API health and model version |
| POST | `/predict` | Generate a late-delivery risk prediction |
| GET | `/docs` | Open interactive Swagger documentation |

### Example health-check response

```json
{
  "status": "ok",
  "model_version": "BAN6800-XGB-1.0"
}
```

### Example prediction request

```json
{
  "order_datetime": "2017-01-15T10:30:00",
  "Type": "DEBIT",
  "Days_for_shipment_scheduled": 4,
  "Order_Item_Discount_Rate": 0.10,
  "Product_Price": 100.0,
  "Order_Item_Quantity": 2,
  "Category_Name": "Cleats",
  "Customer_Segment": "Consumer",
  "Department_Name": "Footwear",
  "Market": "USCA",
  "Order_Region": "Western Europe",
  "Product_Name": "Test Product",
  "Shipping_Mode": "Standard Class"
}
```

### Example prediction response

```json
{
  "model_version": "BAN6800-XGB-1.0",
  "late_delivery_probability": 0.399203,
  "high_risk_flag": false,
  "decision_threshold": 0.4,
  "interpretation": "Risk estimate for decision support; human review is required."
}
```

The request and response above demonstrate the API's input and output structure. The prediction is illustrative and is not a verified historical delivery outcome.

## Running the Project Locally with Docker

### Prerequisites

Install the following:

- Docker Desktop
- Docker Compose
- Git

Docker Desktop must be running before executing the commands.

### 1. Clone the repository

```bash
git clone https://github.com/HD-primus/BAN6800-Supply-Chain-Optimization.git
```

### 2. Navigate into the project folder

```bash
cd BAN6800-Supply-Chain-Optimization
```

### 3. Validate the Docker Compose configuration

```bash
docker compose config
```

This checks whether the Compose configuration is valid.

### 4. Build the Docker images

```bash
docker compose build
```

### 5. Start the application

```bash
docker compose up -d
```

This starts both the API and dashboard services in detached mode.

### 6. Check container status

```bash
docker compose ps
```

Both services should show a running status.

### 7. Access the applications

- Dashboard: http://localhost:8501
- API health check: http://localhost:8000/health
- API documentation: http://localhost:8000/docs

### 8. View application logs

To inspect both services:

```bash
docker compose logs
```

To inspect the API only:

```bash
docker compose logs api
```

To inspect the dashboard only:

```bash
docker compose logs dashboard
```

### 9. Stop the application

```bash
docker compose down
```

This stops and removes the containers and the Compose network. It does not delete the project files or saved model.

## Running Without Docker

The dashboard can also be launched directly using Python.

Create and activate a virtual environment:

```bash
python -m venv .venv
```

Windows Command Prompt:

```cmd
.venv\Scripts\activate
```

Install the project dependencies:

```bash
python -m pip install -r requirements.txt
```

Launch the dashboard:

```bash
python -m streamlit run app.py
```

For the API, open another terminal with the virtual environment activated and run:

```bash
python -m uvicorn api:app --host 127.0.0.1 --port 8000
```

## Testing and Continuous Integration

The project includes automated tests using Pytest.

Run the tests locally:

```bash
python -m pytest -q
```

A GitHub Actions workflow is configured to run automated tests when changes are pushed to the repository.

The CI workflow verifies the configured test suite. It should not be confused with automated production deployment or a complete continuous delivery pipeline.

## Ethical Considerations and Data Governance

The project recognises the importance of responsible data use and model governance.

Key considerations include:

- Excluding direct customer identifiers from the model-ready dataset.
- Preventing target leakage during feature preparation.
- Applying appropriate data access restrictions.
- Interpreting model predictions as decision-support information.
- Maintaining human oversight over operational decisions.
- Monitoring model performance and potential differences across operational groups.
- Recognising that operational group comparisons do not establish demographic fairness or certify a model as unbiased.

## Project Limitations

1. **Public proxy dataset:** DataCo is not Shell Petrochemicals' internal ERP, WMS or TMS data.
2. **Prediction scope:** The implemented predictive component estimates binary late-delivery risk. It does not currently implement inventory allocation, route optimisation or a 14-day bottleneck forecasting model.
3. **Business targets:** Proposed reductions in delivery delays and inventory costs have not been demonstrated through a live operational deployment.
4. **Production readiness:** The Docker implementation has been tested locally. A public cloud deployment, production monitoring infrastructure and automated production CD have not been established.
5. **Human oversight:** Model outputs are estimates and should support, not replace, operational judgement.

## References

Constante, F., Silva, F., & Pereira, A. (2019). *DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS* (Version 1) [Data set]. Mendeley Data. https://doi.org/10.17632/8gx2fvg2k6.1

National Institute of Standards and Technology. (2023). *Artificial Intelligence Risk Management Framework (AI RMF 1.0).* https://doi.org/10.6028/NIST.AI.100-1

Federal Republic of Nigeria. (2023). *Nigeria Data Protection Act, 2023.*

---

## Author

**Hezekiah Destiny**

Nexford University  
BAN6800 – Business Analytics Project
