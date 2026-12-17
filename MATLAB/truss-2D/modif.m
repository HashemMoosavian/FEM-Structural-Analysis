function  [K,P]=modif(nond,K,P,T1)
ii=0;jj=1;
for i=1:nond
    if T1(i,4)==1
        K(2*(i-ii)-1:2*(i-ii),:)=[];
        K(:,2*(i-ii)-1:2*(i-ii))=[];
        P(2*(i-ii)-1:2*(i-ii),:)=[];
        ii=ii+1;
    elseif T1(i,4)==2
        w=T1(i,1);
        K(2*nond+jj-2*ii,2*w-1-2*ii:2*w-2*ii)=[-sin(pi*T1(i,5)/180),cos(pi*T1(i,5)/180)];
        K(2*w-1-2*ii:2*w-2*ii,2*nond+jj-2*ii)=[-sin(pi*T1(i,5)/180);cos(pi*T1(i,5)/180)];
        P(2*nond+jj-2*ii,:)=-T1(i,8)*sind(T1(i,5))+T1(i,9)*cosd(T1(i,5));
        jj=jj+1;        
    end
end