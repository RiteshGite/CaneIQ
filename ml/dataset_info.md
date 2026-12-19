## Dataset has 11 categories

1) Healthy Leaves
2) Dried Leaves
3) Yellow Leaf
4) Viral Disease
5) Smut
6) Sett Rot
7) Pokkah Boeng
8) Grassy Shoot
9) Brown Rust
10) Brown Spot
11) Banded Chlorosis

"The dataset is class-imbalanced, with Brown Spot being the largest class and Pokkah Boeng being the smallest. Therefore, during training we use augmentation and class-weighted loss rather than removing minority disease classes."


# SMOTE
- creates synthetic data points for minority classes
- creates data 
- handles imbalance

# Augmentation 
- Modifies existing images
- creates data 
- handles imbalance

# Class-weighted loss
- Gives minority mistakes more importance
- not creates data
- handles imbalance

# PCA 
- It is a dimensionality reduction technique.
- It transforms a high-dimensional dataset into a smaller set of uncorrelated principal components while retaining as much variance as possible.
- performs feature transformation/extraction by converting original correlated features into a smaller number of uncorrelated principal components.

EfficicentNet-B1
- "EfficientNet-B1 automatically learns hierarchical visual features such as edges, color patterns, textures, shapes and disease-related spatial patterns from the leaf images. These learned features are represented as numerical feature vectors and passed to the classification layer."

- "EfficientNet-B1 learns hierarchical visual representations through multiple convolutional layers. Early layers learn simple visual patterns such as edges and color transitions, while deeper layers learn increasingly complex patterns that can be useful for distinguishing sugarcane diseases. The final learned representation is passed to the classifier for disease prediction."



---------------------------------------------------
Duplicate analysis        ← WE ARE HERE
       ↓
Clean/standardize labels
       ↓
Remove/handle exact duplicates
       ↓
Train / Validation / Test split
       ↓
Check split distribution
       ↓
Data augmentation
       ↓
EfficientNet-B1
       ↓
Class-weighted loss
       ↓
Training
       ↓
Evaluation
       ↓
.pth
       ↓
FastAPI


1) Same-class duplicates
Same image + same label -> ➡️ Keep one copy.

2) Cross-class duplicates
Same image + different labels -> ➡️ Remove both copies from the training dataset.
Because we don't know which label is correct.


                    ORIGINAL DATASET
                         6748
                           │
             ┌─────────────┴─────────────┐
             │                           │
       Same-class duplicates       Cross-class duplicates
             │                           │
          745 groups                 306 groups
             │                           │
       Redundant copies             Label conflicts
             │                           │
       Keep one copy              Remove ambiguous copies
             │                           │
             └─────────────┬─────────────┘
                           ↓
                    CLEAN DATASET
                   ~5389 images


## DATASET SPLIT 
Total classes: 11

Train: 3772
Validation: 808
Test: 809
Total: 5389

## 
                 RAW DATASET
                    6748
                      │
                      ▼
              EDA / DATA QUALITY
                      │
                      ├── Corrupt = 0 ✅
                      ├── Duplicates detected
                      ├── Label conflicts detected
                      └── Class imbalance identified
                      │
                      ▼
               CLEAN DATASET
                    5389
                      │
                      ▼
             STRATIFIED SPLIT
                      │
             ┌────────┼────────┐
             ▼        ▼        ▼
           TRAIN     VAL      TEST
            70%      15%       15%
             │        │        │
             └────────┼────────┘
                      ▼
                NEXT: MODEL
                      │
                EfficientNet-B1




transfer learning.

PCA would reduce the dimensionality of the feature representation, not reduce the number of classes


# What are your features?"
"Since we are using EfficientNet-B1, we don't manually define features such as color, texture, or shape. The CNN automatically learns hierarchical feature representations from the images."

"If we extract the deep feature vector from EfficientNet-B1, PCA could be applied to that feature vector to reduce its dimensionality. But for our main classification pipeline, we don't necessarily need PCA because EfficientNet's learned representation is already suitable for classification."

"EfficientNet learns a compact hierarchical representation of the image through its convolutional layers, and the final classifier uses those learned representations to predict the 11 classes."


                IMAGE
                  │
                  ▼
          EfficientNet-B1
                  │
          Feature Extraction
                  │
                  ▼
        Deep Feature Vector
          e.g. 1280/2048-D
                  │
             ┌────┴────┐
             │         │
          PCA?       No PCA
             │         │
        Reduced      Original
        features     features
             │         │
             └────┬────┘
                  ▼
             Classifier
                  │
                  ▼
              11 Classes

PCA is a possible dimensionality-reduction technique that we studied as part of the feature-reduction analysis. For our current CNN-based image classification pipeline, we found that PCA is not necessary as the primary method because EfficientNet-B1 learns the feature representation automatically. We can still experiment with PCA on extracted deep features and compare the performance.


model is pretrained commonly on ImageNet this is called Transfer Learning. 


# Freeze 
- is layer ke weights ko training mein change mat karo.

# Fine-tune 
- pehle frozen layers mein se kuch ko unlock karke unke weights bhi thoda update karo.

# Transfer learning 
- already trained model ki knowledge ko apne new problem mein use karo.