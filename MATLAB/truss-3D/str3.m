function  stress=str3(nomb,T2,U,c,s,m,L,epsilon0)
for i=1:nomb
    w1=T2(i,2);
    w2=T2(i,3);
    u(1:3,1)=U(3*w1-2:3*w1,1);
    u(4:6,1)=U(3*w2-2:3*w2,1);
    d=[c(i),s(i),m(i),0,0,0;0,0,0,c(i),s(i),m(i)]*u;
    strain(i)=(d(2)-d(1))/L(i);
    stress(i)=strain(i)*T2(i,5)-epsilon0(i)*T2(i,5);
end
  