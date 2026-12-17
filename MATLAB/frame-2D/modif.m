function  [K,P]=modif(nond,K,P,T1)
ii=0;kk=0;jj=1;tt=0;%red(1)=0;
for i=1:nond
    if T1(i,4)==1
        K(3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt,:)=[];
        K(:,3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt)=[];
        P(3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt,:)=[];
        ii=ii+1;
     elseif T1(i,4)==2
        K(3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt-1,:)=[];
        K(:,3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt-1)=[];
        P(3*(i-ii)-2*kk-tt-2:3*(i-ii)-2*kk-tt-1,:)=[];
        kk=kk+1;
     elseif T1(i,4)==3
        w=T1(i,1);
        K(3*nond+jj-3*ii-2*kk-tt,3*w-2-2*kk-3*ii-tt:3*w-1-2*kk-3*ii-tt)=[-sin(pi*T1(i,5)/180),cos(pi*T1(i,5)/180)];
        K(3*w-2-2*kk-3*ii-tt:3*w-1-2*kk-3*ii-tt,3*nond+jj-3*ii-2*kk-tt)=[-sin(pi*T1(i,5)/180);cos(pi*T1(i,5)/180)];
        P(3*nond+jj-2*kk-3*ii-tt,:)=-T1(i,9)*sind(T1(i,5))+T1(i,10)*cosd(T1(i,5));
%         red(jj)=3*nond+jj-2*kk-3*ii;
        jj=jj+1;
     elseif T1(i,4)==4
        K(3*(i-ii)-2*kk-tt,:)=[];
        K(:,3*(i-ii)-2*kk-tt)=[];
        P(3*(i-ii)-2*kk-tt,:)=[];         
        w=T1(i,1);
        tt=tt+1;        
        K(3*nond+jj-3*ii-2*kk-tt,3*w-1-2*kk-3*ii-tt:3*w-2*kk-3*ii-tt)=[-sin(pi*T1(i,5)/180),cos(pi*T1(i,5)/180)];
        K(3*w-1-2*kk-3*ii-tt:3*w-2*kk-3*ii-tt,3*nond+jj-3*ii-2*kk-tt)=[-sin(pi*T1(i,5)/180);cos(pi*T1(i,5)/180)];
        P(3*nond+jj-2*kk-3*ii-tt,:)=-T1(i,9)*sind(T1(i,5))+T1(i,10)*cosd(T1(i,5));
%         red(jj)=3*nond+jj-2*kk-3*ii;
        jj=jj+1;        
    end
end
% Z=jj-1;