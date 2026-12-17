function P=P_evaluate3(T1,nond,s2,UN,T2,nomb,K,Tr,L)
P=zeros(6*nond+s2,1);
for i=1:nond
    F=T1(i,7);
    Mx=T1(i,11);
    My=T1(i,12);
    Mz=T1(i,13);
    alfa1=T1(i,8);
    alfa2=T1(i,9);
    alfa3=T1(i,10);
    P(6*i-5:6*i,1)=[F*cos(pi*alfa1/180);F*cos(pi*alfa2/180);F*cos(pi*alfa3/180);Mx;My;Mz];
end
for i=1:nomb
%     if (or(T2(i,7),T2(i,8)))~=0
    qr=0;qs=0;qt=0;
    for j=1:3
        qt=qt+T2(i,10+j)*Tr(i).a(1,j);        
        qs=qs+T2(i,10+j)*Tr(i).a(2,j);
        qr=qr+T2(i,10+j)*Tr(i).a(3,j);
    end
    qr=-qr;
    F1=Tr(i).a'*[qt*L(i)/2;qs*L(i)/2;qr*L(i)/2;0;-qr*L(i)^2/12;qs*L(i)^2/12;qt*L(i)/2;qs*L(i)/2;qr*L(i)/2;0;qr*L(i)^2/12;-qs*L(i)^2/12];
    e1=T2(i,2);
    e2=T2(i,3);
    O(1:6,1)=P(6*e1-5:6*e1,1);
    P(6*e1-5:6*e1,1)=O(1:6,1)+F1(1:6,1);
    O(1:6,1)=P(6*e2-5:6*e2,1);
    P(6*e2-5:6*e2,1)=O(1:6,1)+F1(7:12,1);
%     end
end
P=P-K*UN;