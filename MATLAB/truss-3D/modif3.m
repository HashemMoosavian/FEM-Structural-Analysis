function  [K,P]=modif3(nond,K,P,T1,T3,T4)
ii=0;jj=1;kk=1;tt=1;
for i=1:nond
    if T1(i,5)==1
        K(3*(i-ii)-2:3*(i-ii),:)=[];
        K(:,3*(i-ii)-2:3*(i-ii))=[];
        P(3*(i-ii)-2:3*(i-ii),:)=[];
        ii=ii+1;
    elseif T1(i,5)==2
        if T1(i,6)==1
            qq=T3(jj,1);
            K(3*nond+jj-3*ii,3*qq-2-3*ii:3*qq-3*ii)=[T3(jj,2),T3(jj,3),T3(jj,4)];
            K(3*qq-2-3*ii:3*qq-3*ii,3*nond+jj-3*ii)=[T3(jj,2);T3(jj,3);T3(jj,4)];
            P(3*nond+jj-3*ii,:)=0;
            jj=jj+1;
        elseif T1(i,6)==2
            pp=T4(kk,1);
            K(3*nond+kk-3*ii,3*pp-2-3*ii:3*pp-3*ii)=[T4(kk,2),T4(kk,3),T4(kk,4)];
            K(3*pp-2-3*ii:3*pp-3*ii,3*nond+kk-3*ii)=[T4(kk,2);T4(kk,3);T4(kk,4)];
            P(3*nond+kk-3*ii,:)=0;
            K(3*nond+kk-3*ii,3*pp-2-3*ii:3*pp-3*ii)=[T4(kk,5),T4(kk,6),T4(kk,7)];
            K(3*pp-2-3*ii:3*pp-3*ii,3*nond+kk-3*ii)=[T3(kk,5);T3(kk,6);T3(kk,7)];
            P(3*nond+kk-3*ii,:)=0;
            kk=kk+1;
        end
    end
end