#include <stdio.h>
#include <stdint.h>
#include <time.h>
#include "mat/mat.h"
#include "rng/rng.h"


#define MAT_SIZE 512
#define BAST_OF_N 8


int main(void){
    float *mat_data = malloc(3 * MAT_SIZE * MAT_SIZE * sizeof(*mat_data));

    Mat a = {.rows = MAT_SIZE, 
             .cols = MAT_SIZE, 
             .data = mat_data + 0 * MAT_SIZE * MAT_SIZE};
    Mat b = {.rows = MAT_SIZE, 
             .cols = MAT_SIZE, 
             .data = mat_data + 1 * MAT_SIZE * MAT_SIZE};
    Mat c = {.rows = MAT_SIZE, 
             .cols = MAT_SIZE, 
             .data = mat_data + 2 * MAT_SIZE * MAT_SIZE};

    func_mat(a, rng_norm);
    func_mat(b, rng_norm);

    uint64_t fastest_ns = UINT64_MAX;
    for(uint8_t i = 0; i < BAST_OF_N; i++){
        uint64_t start_ns = (uint64_t)clock() * (1000000000ULL / CLOCKS_PER_SEC);
        mult_mat(c, a, b);
        uint64_t dur_ns = (uint64_t)clock() * (1000000000ULL / CLOCKS_PER_SEC) - start_ns;
        fastest_ns = __min(fastest_ns, dur_ns);
    }
     
    double dur_s = fastest_ns / 1e9;
    printf("mult_mat speed %.3f s.\n", dur_s);

    free(mat_data);
    return 0;
}