function P=P_evaluate(T1,nond,s2,UN,epsilon0,c,s,T2,nomb,K,INC)
P=zeros(2*nond+s2,1);
for i=1:nond
    F=T1(i,6)/INC;
    alfa=T1(i,7);
    P(2*i-1:2*i,1)=[F*cosd(alfa);F*sind(alfa)];
end
for i=1:nomb
    if (or(T2(i,7),T2(i,8)))~=0
    [Stress(i),~]=MNonLin_Eval(epsilon0(i));         
    e1=T2(i,2);
    e2=T2(i,3);
    O(1:2,1)=P(2*e1-1:2*e1,1);
    P(2*e1-1:2*e1,1)=O(1:2,1)+[-c(i);-s(i)]*T2(i,4)*Stress(i);
    O(1:2,1)=P(2*e2-1:2*e2,1);
    P(2*e2-1:2*e2,1)=O(1:2,1)+[c(i);s(i)]*T2(i,4)*Stress(i);
    end
end
P=P-K*UN;