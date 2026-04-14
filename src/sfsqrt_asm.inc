sfsqrt_f32:
    vsqrtss xmm0, xmm0, xmm0
    ret

sfisqrt_f32:
    vrsqrtss xmm0, xmm0, xmm0
    ret

sfsqrt_f64:
    vsqrtsd xmm0, xmm0, xmm0
    ret

sfisqrt_f64:
    vsqrtsd xmm0, xmm0, xmm0
    mov rax, 0x3FF0000000000000
    vmovq xmm1, rax
    vdivsd xmm0, xmm1, xmm0
    ret
