# FOUNDRY — painted default recruit
The original low-resolution first selectable appearance is replaced with painted, directionally authored full-body artwork calibrated against the seven existing painterly looks. It retains the canonical portrait, all profile identifiers and appearance options, as well as the original legacy sprite files.
Source masters (48 original poses with transparency): https://drive.google.com/file/d/1Mcn5NE7t38TUi-XNvmpZoWOzFbCfMGBh/view
Derived checkpoint and preview: https://drive.google.com/file/d/1CM8p3sDsIBl0xngNat-EyKWfUeKUE_lt/view
Reproduce via `python production/recruit/prepare_painted_default.py PROJECT_ROOT OUTPUT_DIR MASTER_DIR` with Pillow, NumPy and SciPy. Four-direction fallback sheet and seven synchronized Vitalis action atlases are generated, including mask/detail/accessory layers. Gait uses four distinct key poses per direction, gestures are deliberate held key poses rather than a continuous rig. No state change.
