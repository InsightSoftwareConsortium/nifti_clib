# Two datasets that differ only in ".gz" must not be mixed up: the header and
# the voxels must both come from the file that was asked for. The compressed
# image is the larger one, so its voxels cannot be read from the other file.
file(REMOVE_RECURSE ${DIR})
file(MAKE_DIRECTORY ${DIR})

function(run_tool expected_dim)
  execute_process(COMMAND ${TOOL} ${ARGN}
                  RESULT_VARIABLE rv ERROR_VARIABLE err OUTPUT_VARIABLE out)
  if(NOT rv STREQUAL "0")
    message(FATAL_ERROR "'${ARGN}' failed with '${rv}'\n${out}${err}")
  endif()
  if(expected_dim AND NOT out MATCHES "dim +[0-9]+ +8 +3 ${expected_dim} ")
    message(FATAL_ERROR "'${ARGN}' read the wrong header:\n${out}")
  endif()
  if(err MATCHES "ERROR: (Address|Leak)Sanitizer|runtime error:")
    message(FATAL_ERROR "sanitizer report:\n${err}")
  endif()
endfunction()

# -new_dim takes 8 values; nifti_type 1 is .nii and 2 is .hdr/.img
foreach(ext nii img)
  run_tool("" -make_im -new_dim 3 4 4 4 0 0 0 0 -prefix ${DIR}/${ext}.${ext})
  run_tool("" -make_im -new_dim 3 9 9 9 0 0 0 0 -prefix ${DIR}/${ext}.${ext}.gz)
  run_tool("4 4 4" -disp_hdr -field dim -infiles ${DIR}/${ext}.${ext})
  run_tool("9 9 9" -disp_hdr -field dim -infiles ${DIR}/${ext}.${ext}.gz)
  # the last voxel of each image
  run_tool("" -disp_ci 3 3 3 0 0 0 0 -infiles ${DIR}/${ext}.${ext})
  run_tool("" -disp_ci 8 8 8 0 0 0 0 -infiles ${DIR}/${ext}.${ext}.gz)
endforeach()
run_tool("" -disp_ci 8 8 8 0 0 0 0 -infiles ${DIR}/img.hdr.gz)
