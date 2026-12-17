%% Analysis Of 3 Dimension Truss
%% Initial Parameters
clc
clear 
close all
format long
fid=fopen('example1_Bhatti.txt');
fgetl(fid);fgetl(fid);
T1=fscanf(fid,'%g',13*[1,inf]);
fgetl(fid);
T2=fscanf(fid,'%g',8*[1,inf]);
 T1=T1';T2=T2';
fgetl(fid);fgetl(fid);fgetl(fid);
T3=fscanf(fid,'%g',4*[1,inf]);
fgetl(fid);fgetl(fid);
T4=fscanf(fid,'%g',7*[1,inf]);
T4=T4';T3=T3';
fclose(fid);
nond=size(T1,1);% number of node
nomb=size(T2,1);% number of member
s2=0;
for i=1:nond
    if T1(i,5)==2
        s2=s2+1;
    end
end
%% settlement
UN=zeros(3*nond+s2,1);
for i=1:nond
    UN(3*i-2:3*i,1)=[T1(i,11);T1(i,12);T1(i,13)];
end
%% Evluation of Matrix Stiffness
[K,c,s,m,L]=K_evaluate3(T1,T2,nomb,nond,s2);
%% Evaluation of Initial Strain & Tempreture
for i=1:nomb
    epsilon0(i)=T2(i,8)+T2(i,6)*T2(i,7);
end
%% Evaluation Of Force Vector
P=P_evaluate3(T1,nond,s2,UN,epsilon0,c,s,m,T2,nomb,K);
[K,P]=modif3(nond,K,P,T1,T3,T4);
%% Determination Of Unknown Displacement
U=K\P;%(m)
%% Filling of Displacement Vector
for i=1:nond
    if T1(i,5)==1
        UU(1:3*i-3,1)=U(1:3*i-3,1);
        UU(3*i-2:3*i,1)=[T1(i,11);T1(i,12);T1(i,13)];
        UU(3*i+1:length(U)+3,1)=U(3*i-2:length(U),1);
        U=UU;
    end
end        
U=UU(1:3*nond,1);
%% Determination Of Stress Of Truss Members 
stress=str3(nomb,T2,U,c,s,m,L,epsilon0);    
%% Determination of Total Displacement
for i=1:nond
    U_T(i)=(UU(3*i-2)^2+UU(3*i-1)^2+UU(3*i)^2)^.5;
end
    


