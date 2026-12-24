import json
import joblib
import numpy as np
import torch
import torch.nn as nn

with open("feature_manifest.json", "r", encoding="utf-8") as f:
    manifest = json.load(f)

FEATURES = manifest["features"]
scaler = joblib.load("scaler.pkl")

# Ίδια αρχιτεκτονική με το train_mlp.py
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

def fuse_linear_bn(linear: nn.Linear, bn: nn.BatchNorm1d):
    """Συγχωνεύει το Linear + BatchNorm1d σε ένα ισοδύναμο (W, b) για inference."""
    w = linear.weight.detach().numpy()
    b = linear.bias.detach().numpy()

    gamma = bn.weight.detach().numpy()
    beta = bn.bias.detach().numpy()
    mean = bn.running_mean.detach().numpy()
    var = bn.running_var.detach().numpy()
    eps = bn.eps

    scale = gamma / np.sqrt(var + eps)
    w_fused = w * scale[:, None]
    b_fused = (b - mean) * scale + beta
    return w_fused, b_fused

model = RoamMLP(len(FEATURES))
model.load_state_dict(torch.load("best_roam_mlp.pt", weights_only=True, map_location="cpu"))
model.eval()

# Εξαγωγή layers (συγχώνευση των 2 BatchNorm1d)
w1, b1 = fuse_linear_bn(model.net[0], model.net[1])   # 80 -> 128
w2, b2 = fuse_linear_bn(model.net[4], model.net[5])   # 128 -> 64
w3 = model.net[8].weight.detach().numpy()             # 64 -> 32
b3 = model.net[8].bias.detach().numpy()
w4 = model.net[10].weight.detach().numpy()            # 32 -> 1
b4 = model.net[10].bias.detach().numpy()

export = {
    "version": manifest["version"],
    "feature_count": len(FEATURES),
    "features": FEATURES,
    "scaler_mean": np.round(scaler.mean_, 6).tolist(),
    "scaler_scale": np.round(scaler.scale_, 6).tolist(),
    "layers": [
        {"activation": "relu", "weights": np.round(w1, 6).tolist(), "bias": np.round(b1, 6).tolist()},
        {"activation": "relu", "weights": np.round(w2, 6).tolist(), "bias": np.round(b2, 6).tolist()},
        {"activation": "relu", "weights": np.round(w3, 6).tolist(), "bias": np.round(b3, 6).tolist()},
        {"activation": "sigmoid", "weights": np.round(w4, 6).tolist(), "bias": np.round(b4, 6).tolist()},
    ],
}

with open("roam_mlp_weights.json", "w", encoding="utf-8") as f:
    json.dump(export, f)

print("OK -> Αποθηκεύτηκε το roam_mlp_weights.json")