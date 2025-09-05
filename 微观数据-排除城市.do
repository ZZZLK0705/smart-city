clear
import excel "/Users/zzzlk/Desktop/2010-2015.xlsx", sheet("Sheet1") firstrow clear

// drop if City_pre==City_now  // 删除没搬迁过的

drop if missing(sex) | missing(house) | missing(birth) | missing(edu) | missing(occupation)  // 剔除缺失值

* 调整性别代码
replace sex=sex-2 if sex==2
*调整住房编码
replace house=9 if house==1 & year==1
replace house =1 if house==4 & year==1
replace house =10 if house==2 & year==1
replace house =2 if house==5 & year==1
replace house =3 if house==7 & year==1
replace house =4 if house==6 & year==1
replace house =5 if house==3 & year==1
replace house =6 if house==9 & year==1
replace house =7 if house==10 & year==1
* 删除特定教育水平的数据
drop if year == 2  & edu == 5
drop if year == 3  & edu == 5
drop if ta==.
drop if tb==.


rename City_pre city
merge m:1 city using "/Users/zzzlk/Desktop/city_coordinates.dta"
rename latitude lat_pre
rename longitude lon_pre
drop _merge
rename city City_pre

rename City_now city
merge m:1 city using "/Users/zzzlk/Desktop/city_coordinates.dta"
rename latitude lat_now
rename longitude lon_now
drop _merge
rename city City_now


drop if pro_city == .
drop if lon_pre==.
drop if lon_now==.
drop if lat_pre==.
drop if lat_pre==.


geodist lat_pre lon_pre lat_now lon_now, gen(dist_km)
gen far_migration = dist_km > 500         // 远距离迁移（500公里以上）
gen local_migration = dist_km < 100       // 本地迁移
gen log_dist = log(dist_km + 1)           // 取对数（避免 log(0)）

* 生成treat
gen treat = .
replace treat = 1 if ta == 1 & tb == 1  // 两者均为1
replace treat = 2 if ta == 1 & tb == 0  // ta=1, tb=0
replace treat = 3 if ta == 0 & tb == 1  // ta=0, tb=1
replace treat = 4 if ta == 0 & tb == 0  // 两者均为0

* 调整教育水平数据
replace edu = edu - 1 if (year == 2 | year == 3) & edu > 5

* 生成新的处理变量
gen treat_new = (ta == 1)

* 创建交互项和时间变量
gen eduyear = edu * year
gen post = (year == 3)

* 生成年龄变量并进行调整
gen age = 2010 - birth
replace age = 2015 - birth if year ==3
/*
replace age = age - 1 if year == 3
*/

* 调整年份
replace year = year - 1

drop if age < 20 | age > =60
drop if year==0
* 删除特定年龄段的数据
gen age_group = floor((age - 20) / 10)
label define age_group_label 0 "20-29" 1 "30-39" 2 "40-49" 3 "50-60"
label values age_group age_group_label

*提取职业代码
drop if occupation<100
gen first_digit_str = substr(string(occupation), 1, 1)
gen occu = real(first_digit_str)
drop if occu==9
drop if occu==7
replace occu=7 if occu==8 



tab post // 统计 post=0 且 ta=1 时各 City_now 的数量

/*
// post数据不平衡，0比1多一万多条，对post=0的欠采样
// 步骤1：从post=1中随机抽取
preserve
keep if post == 0
set seed 123  // 可修改种子值
sample 20680, count
tempfile post0_sample
save `post0_sample'
restore
// 步骤2：提取所有post=0的数据
preserve
keep if post == 1
tempfile post1_data
save `post1_data'
restore
// 步骤3：合并为新样本
use `post0_sample', clear
append using `post1_data'
*/



tab City_now if post == 1 & ta == 0, sort  // 统计10-15年前流入最频繁的城市


///drop if inlist(City_now, "重庆市", "北京市", "上海市", "深圳市","广州市", "成都市", "武汉市", "天津市", "杭州市")  // 剔除流动最频繁的城市
/*
drop if inlist(City_now, "信阳市", "周口市", "达州市", "驻马店市","韶关市", "资阳市", "南充市", "内江市", "赣州市")  // 剔除流动最频繁的城市
*/

/*
gen w=0
replace w = 1

* tb 权重
replace w = w * 1.7 if tb == 0

* post 权重（提升 post==1）
replace w = w * 1.608 if post == 1
tab tb post [aw=w], cell
*/



/*
///过采样
preserve
keep if tb == 0
expand 1  // 
tempfile oversampled
save `oversampled'
restore
append using `oversampled'
*/

/*
set seed 12345  // 设置种子保证结果可复现
gen u = runiform()
gen keep = .
replace keep = 1 if post == 1
replace keep = 1 if post == 0 & u <= `=19049/24662'
keep if keep == 1

gen v = runiform()
gen keep_1 = .
replace keep_1 = 1 if tb == 0
replace keep_1 = 1 if tb == 1 & v <= `=14513/23706'
keep if keep_1 == 1
*/


///删除tb==1post==0随意的城市人
/*
/// drop if post==0 & tb==1
set seed 12399  // 设置种子保证结果可复现
gen keep = 0
* tb == 1 & post == 0 → 从12895中抽5386
gen u10 = runiform() if tb==1 & post==0

sort u10
gen n10 = _n if tb==1 & post==0
replace keep = 1 if tb==1 & post==0 & n10 <= 1500
replace keep=1 if tb==0
replace keep=1 if post ==1
keep if keep == 1
*/








/*
gen v = runiform()
gen keep_1 = .
replace keep_1 = 1 if tb == 0
replace keep_1 = 1 if tb == 1 & v <= `=14513/23706'
keep if keep_1 == 1
*/

/*
set seed 12345  // 设置种子保证结果可复现
gen u = runiform()
gen keep = 0

* tb == 0 & post == 0 → 从11767中抽5386
gen u00 = runiform() if tb==0 & post==0
sort u00
gen n00 = _n if tb==0 & post==0
replace keep = 1 if tb==0 & post==0 & n00 <= 5386

* tb == 0 & post == 1 → 全部保留
replace keep = 1 if tb==0 & post==1

* tb == 1 & post == 0 → 从12895中抽5386
gen u10 = runiform() if tb==1 & post==0

sort u10
gen n10 = _n if tb==1 & post==0
replace keep = 1 if tb==1 & post==0 & n10 <= 5386

* tb == 1 & post == 1 → 从13663中抽5386
gen u11 = runiform() if tb==1 & post==1

sort u11
gen n11 = _n if tb==1 & post==1
replace keep = 1 if tb==1 & post==1 & n11 <= 5386
keep if keep == 1
*/




encode City_pre, gen(city_code) 



/*
drop if tb==1  // 仅考虑从非智慧城市迁移的人群 
*/

 
logit ta  i.sex  i.post##ib(2).edu##i.tb i.occu i.city_code age i.marriage i.hukou1 i.job_state dist_km , vce(robust)
