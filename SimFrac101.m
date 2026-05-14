%% Simulation in Fractals
% Compare different simulations techniques in order to get lower frequency
% densities from daily data. The classic is to simulate daily returns for
% each day and then convolute the return trajectories. This leads
% inevitable to Gaussian returns, coming from the CLT. Instead, the
% rescaling simulation methods normalizes the daily returns to F(0,1) and
% then rescales the distribution with scaled first two moments from lower frequencies.
%
% Subsequently, we compare the simulated distribution from daily data with
% the realized low frequency distribution.

clear;clc;

%set global commands for font size and line width
size_font=12;
size_line=2;

set(0,'DefaultAxesFontSize',size_font,'DefaultTextFontSize',size_font);
set(0,'defaultlinelinewidth',size_line)

% reset rngs before running
rand('state',0)
randn('state',0)

%% Scaling up the frequency

f=5

%% Prices and returns

% series
    % 1 = for short data set from 2008-1015
    % 2 = for long data set from 1985-2015
series=2

if series==1

load data_daily.mat
assets(40)
prices=data_daily{40}(:,5);

else
    
load prices.mat

end

prices_f=prices(1:f:end);
ret=price2ret(prices);
ret_f=price2ret(prices_f);

[~,s]=stats(ret);
[~,s]=stats(ret_f);

%% Normalized Returns

ret_norm=(ret-mean(ret))./std(ret);

[~,s]=stats(ret_norm);


%% Rescaled Returns

mu_weekly=mean(ret)*f;
sigma_weekly=std(ret)*sqrt(f);

ret_scale=(ret_norm.*sigma_weekly)+mu_weekly;

[~,s]=stats(ret_scale);

%% Convolution
for i=1:f
perm(:,i)=randperm(length(ret),length(ret))';
ret_perm(:,i)=ret(perm(:,i));
end
ret_nonpara=ret_perm(:,1);
for i=2:f
    ret_nonpara=ret_nonpara+ret_perm(:,i);
end

[~,s]=stats(ret_nonpara);


%% Surf (with loop)
%{

for f=2:1:50
[k(:,f-1),t(:,f-1)]=sskernel(ret_scale);
end

surf(k)
xlabel('Frequency, scaled-up to')
ylabel('Möp')
zlabel('Density')
ylim([500 800])

%}

%% Kernel
subplot(2,1,1)
[k1,t1]=sskernel(ret_f);plot(t1,k1);hold all;
%sskernel(ret_norm);
[k2,t2]=sskernel(ret_scale);plot(t2,k2);hold all;
[k3,t3]=sskernel(ret_nonpara);plot(t3,k3);hold all;
ylim([0 max(k2)+4]);xlim([-0.5 0.5])
xlabel('Log-return');ylabel('Frequency')
legend('Empirical','Resampling','Convolution')
title('Kernel Density Estimates')

%% Logkernel
subplot(2,1,2)
scale=0.1;
semilogy(t1,k1+scale);hold all;
semilogy(t2,k2+scale);
semilogy(t3,k3+scale);
;xlim([-0.5 0.5])
xlabel('Return');ylabel('Log-Density')
legend('Empirical','Resampling','Convolution')
xlabel('Log-return');ylabel('Log-Frequency')
title('Kernel Density Estimates on log-scale')


%% Histogram
%{
a=figure()
range=-1:0.01:1;
[k1,t1]=histc(ret_f,range);stairs(range,k1);hold all;
%sskernel(ret_norm);
[k2,t2]=histc(ret_scale,range);stairs(range,k2);hold all;
[k3,t3]=histc(ret_nonpara,range);stairs(range,k3);hold all;
legend('Empirical','Resampling','Convolution')

%}

%% Histogram for low freqency
%{
hist(ret_f,20)
xlabel('Log-returns');ylabel('Frequency')
title('Histogram of yearly log-returns of the S&P 500 from 1985-2015')
%}