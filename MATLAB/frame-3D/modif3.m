function  [K,P,red,Z]=modif3(nond,K,P,T1)
ii=0;jj=1;kk=0;red(1)=0;
for i=1:nond
    if T1(i,5)==1
        K(6*(i-ii)-3*kk-5:6*(i-ii)-3*kk,:)=[];
        K(:,6*(i-ii)-3*kk-5:6*(i-ii)-3*kk)=[];
        P(6*(i-ii)-3*kk-5:6*(i-ii)-3*kk,:)=[];
        ii=ii+1;     
    elseif T1(i,5)==2
        K(6*(i-ii)-3*kk-5:6*(i-ii)-3*kk-3,:)=[];
        K(:,6*(i-ii)-3*kk-5:6*(i-ii)-3*kk-3)=[];
        P(6*(i-ii)-3*kk-5:6*(i-ii)-3*kk-3,:)=[];
        kk=kk+1;   
%      elseif T1(i,4)==3
%         w=T1(i,1);
%         K(3*nond+jj-3*ii-2*kk,3*w-2-2*kk-3*ii:3*w-1-2*kk-3*ii)=[-sin(pi*T1(i,5)/180),cos(pi*T1(i,5)/180)];
%         K(3*w-2-2*kk-3*ii:3*w-1-2*kk-3*ii,3*nond+jj-3*ii-2*kk)=[-sin(pi*T1(i,5)/180);cos(pi*T1(i,5)/180)];
%         P(3*nond+jj-2*kk-3*ii,:)=-T1(i,9)*sind(T1(i,5))+T1(i,10)*cosd(T1(i,5));
%         red(jj)=3*nond+jj-2*kk-3*ii;
%         jj=jj+1;    
    end
end
Z=jj-1;