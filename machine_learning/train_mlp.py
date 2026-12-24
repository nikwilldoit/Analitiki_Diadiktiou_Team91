import json
import joblib
import numpy as np
import pandas as pd
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, mean_absolute_error, r2_score

# settings
SEED = 42
BATCH_SIZE = 256
EPOCHS = 60
LR = 1e-3
PATIENCE = 10
DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")

torch.manual_seed(SEED)
np.random.seed(SEED)

# load manifest & data
with open("feature_manifest.json", "r", encoding="utf-8") as f:
    manifest = json.load(f)

FEATURE_COLS = manifest["features"]
TARGET_COL = manifest["target"]  # "suitability_score"

assert len(FEATURE_COLS) == manifest["feature_count"] == 80, "Mismatch in feature count!"

train_df = pd.read_csv("data/train.csv")
val_df = pd.read_csv("data/validation.csv")
test_df = pd.read_csv("data/test.csv")

X_train = train_df[FEATURE_COLS].values.astype(np.float32)
y_train = train_df[TARGET_COL].values.astype(np.float32).reshape(-1, 1)

X_val = val_df[FEATURE_COLS].values.astype(np.float32)
y_val = val_df[TARGET_COL].values.astype(np.float32).reshape(-1, 1)

X_test = test_df[FEATURE_COLS].values.astype(np.float32)
y_test = test_df[TARGET_COL].values.astype(np.float32).reshape(-1, 1)

# Scaling (fit Only in train set)
scaler = StandardScaler()
X_train = scaler.fit_transform(X_train)
X_val = scaler.transform(X_val)
X_test = scaler.transform(X_test)

joblib.dump(scaler, "scaler.pkl")

# DataLoaders
train_loader = DataLoader(
    TensorDataset(torch.from_numpy(X_train), torch.from_numpy(y_train)),
    batch_size=BATCH_SIZE,
    shuffle=True,
)
val_loader = DataLoader(
    TensorDataset(torch.from_numpy(X_val), torch.from_numpy(y_val)),
    batch_size=BATCH_SIZE,
    shuffle=False,
)

# MLP model
class RoamMLP(nn.Module):
    def __init__(self, in_features: int):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(in_features, 128),
            nn.BatchNorm1d(128),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(128, 64),
            nn.BatchNorm1d(64),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(64, 32),
            nn.ReLU(),
            nn.Linear(32, 1),
            nn.Sigmoid(),
        )

    def forward(self, x):
        return self.net(x)

model = RoamMLP(len(FEATURE_COLS)).to(DEVICE)
criterion = nn.MSELoss()
optimizer = torch.optim.AdamW(model.parameters(), lr=LR, weight_decay=1e-4)

# Training Loop with Early Stopping
best_val_loss = float("inf")
patience_counter = 0

for epoch in range(1, EPOCHS + 1):
    model.train()
    train_loss = 0.0
    for xb, yb in train_loader:
        xb, yb = xb.to(DEVICE), yb.to(DEVICE)
        optimizer.zero_grad()
        preds = model(xb)
        loss = criterion(preds, yb)
        loss.backward()
        optimizer.step()
        train_loss += loss.item() * xb.size(0)
    train_loss /= len(train_loader.dataset)

    model.eval()
    val_loss = 0.0
    with torch.no_grad():
        for xb, yb in val_loader:
            xb, yb = xb.to(DEVICE), yb.to(DEVICE)
            preds = model(xb)
            val_loss += criterion(preds, yb).item() * xb.size(0)
    val_loss /= len(val_loader.dataset)

    print(f"Epoch {epoch:02d}/{EPOCHS} | Train MSE: {train_loss:.5f} | Val MSE: {val_loss:.5f}")

    if val_loss < best_val_loss:
        best_val_loss = val_loss
        patience_counter = 0
        torch.save(model.state_dict(), "best_roam_mlp.pt")
    else:
        patience_counter += 1
        if patience_counter >= PATIENCE:
            print(f"Early stopping στο epoch {epoch}.")
            break

# Rate the Test Set
model.load_state_dict(torch.load("best_roam_mlp.pt", weights_only=True))
model.eval()
with torch.no_grad():
    test_preds = model(torch.from_numpy(X_test).to(DEVICE)).cpu().numpy().ravel()

y_true = y_test.ravel()
print("\n--- Test Set Results ---")
print(f"RMSE: {np.sqrt(mean_squared_error(y_true, test_preds)):.5f}")
print(f"MAE:  {mean_absolute_error(y_true, test_preds):.5f}")
print(f"R2:   {r2_score(y_true, test_preds):.5f}")
print("\nΑποθηκεύτηκαν: best_roam_mlp.pt, scaler.pkl")