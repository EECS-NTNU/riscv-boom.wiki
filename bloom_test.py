import math
# https://hackernoon.com/probabilistic-data-structures-bloom-filter-5374112a7832

# 1% false positive rate
p = 0.01
# number of elements
n = 400
# m and optimal k dependent on n and p
m = -(n*math.log(p)/(math.log(2)**2))
k = m/n*math.log(2)
print(m, k)




# https://www.wolframalpha.com/input/?i=solve+p+%3D+%281-e**%28%28-kn%29%2Fm%29%29**k+for+m
p = 0.01
n = 200
k = 3
# m dependent on k, n, and p
m = -(k*n)/math.log(1- p**(1/k))
print(m)


k = 2
m = 4096
p = 0.01
n = (-(k/m)/math.log(1- p**(1/k)))**-1
n2 = math.log(1- p**(1/k))/(-k/m)
print("n", n, n2)
n = -m * math.log(1- p**(1/k))
print("n modified", n)


n = 400
k = 4
m = 2048
p = (1-math.e**((-k*n)/m))**k
print("conventional", 1/p)
# Parallel Partitioned Bloom Filters - one array per hash function
p = (1-math.e**((-n)/m))**k
print("modified", 1/p)
p = (1-math.e**((-n)/(m/k)))**k
print("modified - same storage", 1/p)