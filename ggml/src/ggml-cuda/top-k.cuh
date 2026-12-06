#include "common.cuh"

void ggml_cuda_op_top_k(ggml_backend_cuda_context & ctx, ggml_tensor * dst);

// mix: size of a TOP_K output including the radix scratch reserved after it (legacy pool only)
size_t ggml_cuda_top_k_get_alloc_size(int device, const ggml_tensor * dst);
