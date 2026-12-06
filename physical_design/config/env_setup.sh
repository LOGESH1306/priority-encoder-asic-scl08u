#========= HOME DIRECTORY PATH ==============================================
export HOME=/labroot

#================== OpenLane DIRECTORY PATH ==================================
export OPENLANE_PATH="/labroot/OpenLane"

#========= MY_DTECH_DIR_PATH ===============================================
export MY_DTECH_DIR_PATH="/labroot/my_dtech_cp8d"

#============= SCL CP8D PDK FILES PATH ======================================
export PDK_ROOT="$MY_DTECH_DIR_PATH/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
export PDK=scl_cp8d

#================== KLAYOUT ================================================
export KLAYOUT_PATH="$PDK_ROOT/$PDK/libs.tech/klayout"

#================== ENVIRONMENT SUMMARY ==================================================================

echo "========================================================================"
echo " Environment Variables Sourced Successfully!"
echo "========================================================================"
echo " HOME        : $HOME"
echo " MY_DTECH_DIR    : $MY_DTECH_DIR_PATH"
echo " PDK_ROOT    : $PDK_ROOT"
echo " PDK         : $PDK"
echo " OPENLANE_PATH   : $OPENLANE_PATH"
echo "========================================================================"
echo " Please verify that the displayed paths match your actual directories."
echo "========================================================================"
