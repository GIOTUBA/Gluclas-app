function [uhat, res,res_rel, gamma, itergamma]=smoothdiscrepancy(ts,ys, B, sigma2, tv,m,gamma)

% This function provides the smoothed version of the noise signal ys,
% together with the residuals and the "gamma" that satisfies the
% discrepancy criterion - do not modify

ns=length(ys); nv=length(tv); passo=tv(2)-tv(1);

vt=zeros(nv,1);
for k=1:ns
      ct=ts(k)/passo;
      vt(ct)=1;
end

Gv=eye(nv);
G=Gv(vt==1,:);
if m==0
      F=eye(nv);
else
      c(1)=1; c(2,1)=-1; c(nv,1)=0;
      r(1)=1; r(1,nv)=0;
      DELTA=toeplitz(c,r);
      F=DELTA;
      for k=2:m
      F=F*DELTA;
      end  
end
% disp(size(F))
% epsilon=10^-6;
epsilon=0;
sigmaU = inv(F'*F + epsilon * eye(size(F, 2)));


BI12= ones(ns,1)./sqrt(diag(B));
convergenza=0; itergamma=0;
if nargin==7
      uhat=sigmaU*G'*inv(G*sigmaU*G'+gamma*B)*ys;
      yp=G*uhat; 
      res=(ys-yp);
      res_rel=(ys-yp)./ys;
      convergenza=1;
end
gmin=1e-10; 
gmax=1e+10;
while convergenza==0
    itergamma=itergamma+1;
    gamma=10^((log10(gmin)+log10(gmax))/2);
    uhat=sigmaU*G'*inv(G*sigmaU*G'+gamma*B)*ys;
    yp=G*uhat;
    res=(ys-yp);
    res_rel=(ys-yp)./ys;
    rw=BI12.*res;
    wrss=rw'*rw;
    if wrss> ns*sigma2
      gmax= gamma; 
    else
      gmin = gamma; 
    end 
    if abs((wrss-ns*sigma2)/wrss)<0.001
       convergenza=1;
    end 
end
