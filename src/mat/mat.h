#ifndef _MAT_H
# define _MAT_H


typedef struct
{
    uint32_t rows, cols;
    float *data;
} Mat;


void func_mat(Mat m, float f(void));
void mult_mat(Mat c, Mat a, Mat b);
void mat_print(Mat m);

# endif
