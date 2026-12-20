# Day 07 - Sum 1 to 10


addi t0,x0,0       #sum=0(t0 is x5)
addi t1,x0,10      #counter =10(t1 is x6),counts down to x0
loop:
    add t0,t0,t1   #sum=sum+counter
    addi t1,t1,-1  #counter=counter-1
    bne t1,x0,loop #if counter!=0 jump back to loop