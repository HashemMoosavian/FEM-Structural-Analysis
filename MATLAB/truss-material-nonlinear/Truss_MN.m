%% Analyzing 2-D Truss with Material Nonlinearity

%   Warning:  it doesnt work for tempreture,initial strain & stress yet
%              The roller support with settlement doesnt work
%    this program can not be used for unloading


% if you have no support R1=0
% if you have pined support R1=1
% if you have inclined roller support R1=2
% the function [MNonLin_Eval(Epsilon)] is used for stress-strain behavior (in lines 55 & 91 )
clc
clear 
close all
format long
%% Reading Data
fid=fopen('input.txt');
fgetl(fid);fgetl(fid);
T1=fscanf(fid,'%g',9*[1,inf]);
fgetl(fid);
T2=fscanf(fid,'%g',8*[1,inf]);
T1=T1';T2=T2';
fclose(fid);
%%
nond=size(T1,1);
nomb=size(T2,1);
INC=1000; % increment of load
tol=.01;%tolerance
%% Determine Roller Supports
s2=0;
for i=1:nond
    if T1(i,4)==2
        s2=s2+1;
    end
end
%% Define prescribed Displacement(Support Settlement)
UN=zeros(2*nond+s2,1);
U_ult=zeros(2*nond+s2,1);
for i=1:nond
    UN(2*i-1:2*i,1)=[T1(i,8);T1(i,9)];
end
%%
Stress=zeros(1,nomb);
epsilon0=zeros(1,nomb);
ET=zeros(1,nomb);
strain1=zeros(1,nomb);
for i=1:nomb
    epsilon0(i)=T2(i,8)+T2(i,6)*T2(i,7);
end
[U_ult]=modif2(nond,U_ult,T1);
strain(1:nomb)=-epsilon0(1:nomb);
[c,s,L]=Parameter_evaluate(T1,T2,nomb);

for j=1:INC % this loop indicates the increments of loads
    U=zeros(2*nond+s2,1);
    [U]=modif2(nond,U,T1);
    UU=[];
    UN1=UN/INC;   
    sx(1:nond)=T1(1:nond,8)/INC;
    sy(1:nond)=T1(1:nond,9)/INC;
    strain=strain+strain1;
    strain1=zeros(1,nomb);
    for k=1:1000 % this loop indicates the iteration of each increment for convergence
        %k
        for ii=1:nomb
            [~,ET(ii)]=MNonLin_Eval(strain(ii)+strain1(ii));
        end
        [K]=K_evaluate(T2,nomb,nond,s2,ET,c,s,L);
        if k~=1
            UN1=zeros(2*nond+s2,1); % prescribed displacement   
        end
        deltaP=P_evaluate(T1,nond,s2,UN1,epsilon0,c,s,T2,nomb,K,INC);        
        [K,deltaP]=modif(nond,K,deltaP,T1);
        Psi(k).it=K*U-deltaP; 
        if k>1
            Norm=norm(Psi(k).it)-norm(Psi(k-1).it);
            if Norm>0
                Q='divergence';          
                break
            end
            if (Norm/norm(Psi(1).it))<tol;
                Q='convergence';
                break               
            end
        end        
        deltaU=-K\Psi(k).it;
        U=U+deltaU;
        U3=U; 
        % in this loop the displacement vector is filled
        for i=1:nond
            if T1(i,4)==1
                if k~=1
                    sx(i)=0;
                    sy(i)=0;
                end
                UU(1:2*i-2,1)=U3(1:2*i-2,1);
                UU(2*i-1:2*i,1)=[sx(i);sy(i)];
                UU(2*i+1:length(U3)+2,1)=U3(2*i-1:length(U3),1);  
                U3=UU;                
            end
        end
        U3(2*nond+1:2*nond+s2,1)=[];
        strain1=str(nomb,T2,U3,c,s,L);       
    end
    U_ult=U+U_ult;  
    d=strcmp(Q,'divergence');  
    if d==1
        'divergence'
        break
    end

    
    % if you dont want to plot exclude the 3 below lines.
    
%     ww=size(deltaP);
%     say(j,1:ww)=(deltaP(1:ww))*j;
%     sax(j,1:ww)=(U_ult(1:ww));
end

% node=1;
% X=sax(1:INC,node);
% Y=say(1:INC,node);
% t=plot(X,Y,'-mo','MarkerEdgeColor','b',...
%                 'MarkerFaceColor','b','markersize',4);
% xlabel('U(Displacement Of Node)')
% ylabel('P(Nodal Force)')
% set(t,'Color','blue','linewidth',.5)

% if you dont want to plot figure you must omit 7 above lines 

for ii=1:nomb
    [Stress(ii),~]=MNonLin_Eval(strain(ii));
    F_int(ii)=Stress(ii)*T2(ii,4);
end 
% this part is used for examine the correctness of answers
PP=zeros(2*nond,1);
for ii=1:nomb
    Ar=[c(ii),0;s(ii),0;0,c(ii);0,s(ii)]*[-F_int(ii);F_int(ii)];
    O1(1:2,1)=Ar(1:2,1);
    O2(1:2,1)=Ar(3:4,1);
    w1=T2(ii,2);w2=T2(ii,3);
    PP(2*w1-1:2*w1,1)=PP(2*w1-1:2*w1,1)+O1(1:2,1);
    PP(2*w2-1:2*w2,1)=PP(2*w2-1:2*w2,1)+O2(1:2,1);    
end





