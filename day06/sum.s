sum_array:
        ble     a1,zero,.L4  #if n<=0 skip the loop and return 0
        mv      a5,a0        #a5=current pointer(starts at arr)
        slli    a1,a1,2      #a4=n<<2 (same as n*4 bytes)
        add     a3,a0,a1     #a4=arr+n*4 (stop marker just PAST last element)
        li      a0,0         #a0=0 (running sum - doubles as return box)
.L3:                         # loop top
        lw      a4,0(a5)     #load: read current int into box a3
        addi    a5,a5,4      #move pointer 4 bytes forward(next int)
        add     a0,a0,a4     #running sum=running sum+a3
        bne     a5,a3,.L3    #branch:if pointer !=stop marker,jump to .L3
        ret                  #done return sum in a0
.L4:
        li      a0,0         #return 0 when n<=0
        ret