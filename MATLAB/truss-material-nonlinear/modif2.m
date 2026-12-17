function  [P]=modif2(nond,P,T1)
ii=0;
for i=1:nond
    if T1(i,4)==1
        P(2*(i-ii)-1:2*(i-ii),:)=[];
        ii=ii+1;
    end
end