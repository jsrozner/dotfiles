# Josh 05/2026: forgot why i added thi
## Shutdown the server after no activity for an hour
c.ServerApp.shutdown_no_activity_timeout = 60 * 60  

## Shutdown kernels after no activity for 20 minutes
c.MappingKernelManager.cull_idle_timeout = 20 * 60  

## Check for idle kernels every two minutes
c.MappingKernelManager.cull_interval = 2 * 60  

