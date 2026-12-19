get_third:
        lw      a0,8(a0)   #start at address a0 skip +8 bytes read into a0
        ret                #return that loaded int in a0