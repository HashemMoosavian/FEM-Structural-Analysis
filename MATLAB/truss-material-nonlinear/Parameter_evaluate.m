function [c,s,L]=Parameter_evaluate(T1,T2,nomb)
for i=1:nomb
    x1=T1(T2(i,2),2);
    x2=T1(T2(i,3),2);
    y1=T1(T2(i,2),3);
    y2=T1(T2(i,3),3);
    L(i)=((x2-x1)^2+(y2-y1)^2)^.5;
    c(i)=(x2-x1)/L(i);
    s(i)=(y2-y1)/L(i);
end

