%% Analysis Of 2 Dimension Truss
% if you have no support R1=0
% if you have pined support R1=1
% if you have inclined roller support R1=2
clc
clear 
close all
format long
fid=fopen('Problem4-6_Bhatti.txt');
fgetl(fid);fgetl(fid);
T1=fscanf(fid,'%g',9*[1,inf]);
fgetl(fid);
T2=fscanf(fid,'%g',8*[1,inf]);
T1=T1';T2=T2';
fclose(fid);
nond=size(T1,1);% number of node
nomb=size(T2,1);% number of member
s2=0;
for i=1:nond
    if T1(i,4)==2
        s2=s2+1;
    end
end
UN=zeros(2*nond+s2,1);
for i=1:nond
    UN(2*i-1:2*i,1)=[T1(i,8);T1(i,9)];
end
% for i=1:nond
%      if T1(i,4)==1
%         UN(2*i-1:2*i,1)=[T1(i,8);T1(i,9)];
%      end
% end
[K,c,s,L]=K_evaluate(T1,T2,nomb,nond,s2);
for i=1:nomb
    epsilon0(i)=T2(i,8)+T2(i,6)*T2(i,7);
end
P=P_evaluate(T1,nond,s2,UN,epsilon0,c,s,T2,nomb,K);
[K,P,red,jj]=modif(nond,K,P,T1);
U=K\P; %(m)
for i=1:nond
    if T1(i,4)==1
        UU(1:2*i-2,1)=U(1:2*i-2,1);
        UU(2*i-1:2*i,1)=[T1(i,8);T1(i,9)];
        UU(2*i+1:length(U)+2,1)=U(2*i-1:length(U),1);
        U=UU;
    end
end        
U=U(1:2*nond,1);
stress=str(nomb,T2,U,c,s,L,epsilon0);    





