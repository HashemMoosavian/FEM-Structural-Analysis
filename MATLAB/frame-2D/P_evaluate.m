function P=P_evaluate(T1,nond,s2,UN,T2,nomb,K,Tr,L)
P=zeros(3*nond+s2,1);
for i=1:nond
    F=T1(i,6);
    M=T1(i,8);
    alfa=T1(i,7);
    P(3*i-2:3*i,1)=[F*cos(pi*alfa/180);F*sin(pi*alfa/180);M];
end
for i=1:nomb
%     if (or(T2(i,7),T2(i,8)))~=0
    qt=T2(i,7);
    qs=T2(i,8);
    F1=Tr(i).a'*[qs;qt;qt*L(i)/6;qs;qt;-qt*L(i)/6]*L(i)/2;
    e1=T2(i,2);
    e2=T2(i,3);
    O(1:3,1)=P(3*e1-2:3*e1,1);
    P(3*e1-2:3*e1,1)=O(1:3,1)+F1(1:3,1);
    O(1:3,1)=P(3*e2-2:3*e2,1);
    P(3*e2-2:3*e2,1)=O(1:3,1)+F1(4:6,1);
%     end
end
P=P-K*UN;