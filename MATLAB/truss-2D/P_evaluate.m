function P=P_evaluate(T1,nond,s2,UN,epsilon0,c,s,T2,nomb,K)
P=zeros(2*nond+s2,1);
for i=1:nond
    F=T1(i,6);
    alfa=T1(i,7);
    P(2*i-1:2*i,1)=[F*cos(pi*alfa/180);F*sin(pi*alfa/180)];
end
for i=1:nomb
    if (or(T2(i,7),T2(i,8)))~=0
    e1=T2(i,2);
    e2=T2(i,3);
    O(1:2,1)=P(2*e1-1:2*e1,1);
    P(2*e1-1:2*e1,1)=O(1:2,1)+[-c(i);-s(i)]*T2(i,5)*T2(i,4)*epsilon0(i);
    O(1:2,1)=P(2*e2-1:2*e2,1);
    P(2*e2-1:2*e2,1)=O(1:2,1)+[c(i);s(i)]*T2(i,5)*T2(i,4)*epsilon0(i);
    end
end
P=P-K*UN;