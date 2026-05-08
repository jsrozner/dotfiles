# set up conda env
# see, e.g., https://developer.apple.com/metal/pytorch/
# and https://medium.com/@mustafamujahid01/pytorch-for-mac-m1-m2-with-gpu-acceleration-2023-jupyter-and-vs-code-setup-for-pytorch-included-100c0d0acfe2

# create new conda env
conda install jupyterlab notebook
conda install -c conda-forge nb_conda_kernels jupyterlab notebook
conda install pytorch torchvision torchaudio -c pytorch-nightly
pip3 install --pre torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/nightly/cpu

# test: python
#import torch
#if torch.backends.mps.is_available():
#    mps_device = torch.device("mps")
#    x = torch.ones(1, device=mps_device)
#    print (x)
#else:
#    print ("MPS device not found.")