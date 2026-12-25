#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include "mat.h"


void func_mat(Mat m, float f(void)){
    for(size_t i = 0; i < m.rows * m.cols; i++){
        m.data[i] = f();
    }
}


void mult_mat(Mat c, Mat a, Mat b){
    memset(c.data, 0, c.rows * c.cols * sizeof(*c.data));
    for (size_t i = 0; i < c.rows; i++){
        for (size_t k = 0; k < c.cols; k++){
            for (size_t j = 0; j < c.cols; j++){
                c.data[i * c.cols + j] += a.data[i * c.cols + k] * b.data[k * c.cols + j];
            }
        }
    }
}
/*
void mult_mat(Mat c, Mat a, Mat b){
    for (size_t i = 0; i < c.rows; i++){
        for (size_t j = 0; j < c.cols; j++){
            uint32_t c_idx = i * c.cols + j;
            c.data[c_idx] = 0.0f;
            for (size_t k = 0; k < c.cols; k++){
                c.data[c_idx] += a.data[i * c.cols + k] * b.data[k * c.cols + j];
            }
        }
    }
}
*/


void mat_print(Mat m){
    for (size_t i = 0; i < m.rows; i++){
        for (size_t j = 0; j < m.cols; j++){
            printf(" %6.2f", m.data[i * m.cols + j]);
        }
        printf("\n");
    }
}