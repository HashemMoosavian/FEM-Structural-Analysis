function  stress=str(nomb,T2,U,c,s,L,epsilon0)
for i=1:nomb
    w1=T2(i,2);
    w2=T2(i,3);
    u(1:2,1)=U(2*w1-1:2*w1,1);
    u(3:4,1)=U(2*w2-1:2*w2,1);
    d=[c(i),s(i),0,0;0,0,c(i),s(i)]*u;
    strain(i)=(d(2)-d(1))/L(i);
    stress(i)=strain(i)*T2(i,5)-epsilon0(i)*T2(i,5);
end
  