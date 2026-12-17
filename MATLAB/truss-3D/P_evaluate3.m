function P=P_evaluate3(T1,nond,s2,UN,epsilon0,c,s,m,T2,nomb,K)
P=zeros(3*nond+s2,1);
for i=1:nond
    F=T1(i,7);
    alfa1=T1(i,8);
    alfa2=T1(i,9);
    alfa3=T1(i,10);
    P(3*i-2:3*i,1)=[F*cos(pi*alfa1/180);F*cos(pi*alfa2/180);F*cos(pi*alfa3/180)];
end
for i=1:nomb
    if (or(T2(i,7),T2(i,8)))~=0
    e1=T2(i,2);
    e2=T2(i,3);
    O(1:3,1)=P(3*e1-2:3*e1,1);
    P(3*e1-2:3*e1,1)=O(1:3,1)+[-c(i);-s(i);m(i)]*T2(i,5)*T2(i,4)*epsilon0(i);
    O(1:3,1)=P(3*e2-2:3*e2,1);
    P(3*e2-2:3*e2,1)=O(1:3,1)+[c(i);s(i);m(i)]*T2(i,5)*T2(i,4)*epsilon0(i);
    end
end
P=P-K*UN;