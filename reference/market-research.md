# 쓰레드 시장조사 메모 (후킹·이미지·구매 연결)

사장님 상시 지시(12/8): 게시만 하지 말고, 반응 좋은 후킹·이미지를 조사하고 구매 연결 방법을 정리해 적용할 것.
이 파일은 매 실행마다 새로 알게 된 것을 날짜와 함께 덧붙인다.

## 2026-12-08 1차 조사

### 외부 자료에서 확인한 것
1. 답글이 가장 큰 신호. 좋아요보다 답글(대화)이 도달에 더 크게 반영된다는 설명이 공통적. 글 끝 질문이 답글을 늘린다고 함. (mirra.my 2026 정리, 수치는 출처 불명)
2. 작성자가 댓글에 답한 글은 평균 참여가 약 42% 높았음(Buffer, 12.8만 개 글 분석, 상관관계). 게시 후 댓글에 답하는 것 자체가 성과 요인.
3. 외부 링크가 본문에 있으면 덜 퍼진다는 설명. 링크는 프로필이나 답글 쪽. 우리는 11/18부터 link false라 이 점은 이미 맞음.
4. 게시 후 첫 1시간 반응이 중요하다는 설명. 추천 시간대 오전 8~9시, 낮 12~1시, 저녁 8~10시. 현재 07:20 / 21:00은 대체로 맞음(아침은 조금 이름).
5. 판매 연결 사례(셀러 블로그·오픈애즈): 장점 나열보다 "구매를 망설이는 순간의 질문"을 글감으로. 댓글에서 상황을 물어 좁혀 주고, 답은 DM보다 공개 댓글로 남겨 다른 사람도 보게. 고정 댓글·프로필에 스토어 안내.

### 우리 계정에 적용하는 규칙
1. 메인 또는 답글 끝을 "치니는 어느 쪽?" 같은 쉽게 답할 수 있는 질문으로 끝내는 글을 하루 1개 이상. (좋아요 구걸은 금지 유지)
2. 망설임 질문을 글감으로: "와사비나 매워요?", "상추랑 뭐가 달라요?", "받으면 바로 먹어야 해요?" 같은 질문형. 답은 2번 사실(아삭→코끝 찡, 기름진 맛 잡음, 당일 수확·발송) 안에서만.
3. 사진: 첫 장은 사람 손·다발·밥/면 위 한 장처럼 먹는 장면이 바로 보이는 것. 김치·무침류(lib_food 다수)는 2번 사실(쌈·밥·라면) 밖의 요리라 첫 장으로 쓰지 않음.
4. 링크는 계속 붙이지 않음. 구매 연결은 사장님이 계정에서 직접 댓글 답할 때 안내하는 방식이 맞음(아래 제안).

### 사장님·팀장께 제안(직접 하지 않음)
1. 게시 후 1시간 안에 달린 댓글에 사장님이 직접 짧게 답해 주기. 구매 문의 댓글에는 공개 답글로 "스마트스토어에서 와사비나 검색" 정도 안내.
2. 프로필 소개·링크에 스마트스토어가 걸려 있는지 확인(계정 설정은 사장님 영역).
3. 우리 글 성과(조회·답글 수)를 숫자로 보려면 쓰레드 인사이트 권한(threads_manage_insights)이 있는 토큰이 필요. 지금 저장소에는 성과 수집 기능이 없어, 사장님 승인 시 GitHub Actions로 매일 조회수·답글 수를 posted.json 옆에 기록하는 기능을 추가 제안.

### 출처
https://www.mirra.my/ko/blog/threads-algorithm-complete-guide-2026
https://buffer.com/resources/threads-comments-engagement/
https://www.openads.co.kr/content/contentDetail?contsId=21497
https://sellernow.co.kr/post/500261

## 2026-12-08 2차 조사 (21:3x, 사장님 질문 "충분히 시장조사 한 거 맞아?" 대응)

### 솔직한 현황
1. 지금까지 조사는 레퍼런스 1개 계정(@masigguma__ 50개 글, 11/18 수집)과 일반 글쓰기 자료가 전부라 '지금 쓰레드에서 뭐가 잘 되는지'를 넓게 본 건 아님.
2. 우리 글 성과(조회·답글)는 인사이트 권한이 없어 숫자로 못 봄. 클라우드에서는 threads.com 글 본문을 직접 열 수 없음(robots 차단). 검색 결과에 노출된 글 첫 줄만 볼 수 있음.

### 이번에 새로 확인한 것
1. 메타 쓰레드 책임자들: 대화를 만드는 글이 추천될 가능성이 높고, 작성자가 댓글에 직접 답하라고 권함. 동시에 '참여 유도 미끼(engagement bait)'가 늘어 단속 중이라고 밝힘(Business Insider 2024-10). 주 2~5회 게시, 주말 반응이 높을 수 있다고 함.
   → '이 글 보이시나요', '끝까지 봐줘', '보이면 운명' 같은 알고리즘 유도형은 미끼로 읽힐 위험. 주 1회 이하로 줄이고, 글 내용(맛·상황)과 이어지는 질문으로 대체.
2. 오픈애즈(터진 글 복제 분석): 짧은 문장·반말·질문 끝맺음 같은 겉모양은 성과 원인이 아님. 반응을 만든 건 ① 독자가 이미 느끼던 불편을 구체적으로 말한 문장 ② 기존 생각을 살짝 흔드는 문장 ③ 특정 사람을 부르는 문장. 결론이 정해진 질문은 광고처럼 읽힌다는 반응.
3. snsmeme(첫 문장 후킹): 유형은 문제형·반전형·조건형(특정 상황 독자 부르기)·질문형(양자택일처럼 답하기 쉬운 것)·숫자형. 첫 문장은 약속이고 두 번째 문장이 증명해야 함. 브랜드 계정은 과장보다 기준 제시가 나음.
4. 검색에 노출된 실제 판매·농가 글 첫 줄 예: "맛있는 사과 고르는 법? 그냥 저 믿으세요"(질문+확신형, 고르는 기준 제시), "스친이 ~ 좋아하구나! 수확직후 발송되니까"(댓글 답글에서 산지 발송 강조), "누구는 스레드에서 판매글 쓰지 마라더라고"(판매 고민 공감형), "그거 알아? 오늘이 12월의 첫날이래!"(시즌 질문형).

### 우리 글에 바로 적용할 규칙 (추가)
1. 조건형 첫 줄을 늘림: "삼겹살 먹고 입이 느끼해지는 치니라면" 처럼 고기 먹는 상황을 콕 집어 부르기. 두 번째 줄이 바로 그 답(기름진 맛 잡아줌)이 되게.
2. 고르는 기준형(사과 글 구조 참고, 문장 복사 금지): "쌈채소 고를 때 이것만 봐" → 2번 사실(아삭함, 당일 수확·발송) 안에서만.
3. 알고리즘 유도형은 주 1회 이하. 보류 중 12/9 07:20 '이 글 보이시나요...?'는 교체 후보로 팀장 컨펌 요청.
4. 질문은 결론이 정해진 것 말고 진짜 갈리는 것(삼겹살 vs 목살, 쌈파 vs 그냥파)으로.
5. 댓글 답글이 구매 연결 핵심: 사장님이 게시 후 1시간 안에 공개 답글로 "당일 수확해서 보내요" 같은 사실 한 줄 + 스마트스토어 검색 안내(제안 유지).

### 출처
https://businessinsider.in/tech/news/metas-head-of-threads-shares-advice-about-how-and-when-to-post-as-the-debate-swirls-around-engagement-bait/amp_articleshow/114227410.cms
https://www.openads.co.kr/content/contentDetail?contsId=21245
https://snsmeme.com/blog/threads-first-line-hook-choice
https://www.threads.com/@im_g_apple/post/DWnsTmwk_62
https://www.threads.com/@jakmok.tv/post/DIsrollJDTF
https://www.threads.com/@comegoods/post/DQBxksGER6D
https://www.threads.com/@won_bohum/post/DgYqRr6Ert-

## 2026-12-08 3차 조사 (21:4x, 팀장 요청 213801·214002: 상위글 첫 줄 20개 이상 유형별 정리)

### 조사 방법과 한계
1. 웹 검색으로 노출된 쓰레드 농산물·먹거리·쌈채소 계정 글 24개의 첫 줄을 모음.
2. 반응 수(조회·좋아요·답글)는 클라우드에서 threads.com 글을 열 수 없어 하나도 확인하지 못함. 아래 표의 반응 칸은 모두 "확인 불가". 검색에 노출됐다는 것만 알 수 있음.
3. 그래서 "어느 유형이 몇 배 잘 된다"는 말은 못 함. 유형별로 자주 보이는 것, 우리 규칙(지어내기·좋아요 구걸·가격 금지)과 맞는지로만 판단함.

### 첫 줄 모음 (계정 / 첫 줄 요약 / 유형 / 우리 사용 여부)
1. honey_sweet_farm / 솎음 상추가 뭔지 아는 스친 있어? → 식감 설명 / 낯선 이름 질문형 / 사용(와사비나도 처음 듣는 사람이 많음)
2. farmoni_dreamfarmer2010 / 한국의 칼솟타다 함양파 / 아는 것에 빗대기 / 사용(끝맛이 와사비처럼 찡)
3. bu_sa_sorry / 맛있는 사과 고르는 법? 그냥 저 믿으세요 / 고르는 기준·확신형 / 사용(쌈채소 고르는 기준)
4. healty_fourseasonsmarket / 혹시 햇사레 복숭아 좋아하는 스치니? / 조건형 부르기 / 사용
5. witchsjam / 단감 좋아하는 할배입맛 스치니들 혹시 있어? 난 사실 단감 별로 / 조건형+솔직 고백 / 구조만 참고
6. p_pp_each_s / 혹시 사과 좋아하는 사람 있어? ... 좋아요 한 번만 / 조건형+미끼 / 조건형만, 좋아요 부탁·재구매 수치는 금지
7. nayana.moongi / 삼겹살 구울 때 이거 넣으라는 거 알려준 스치니 절 받아 / 정체 숨긴 발견형 / 남이 알려줬다는 설정은 지어내기라 금지, '이거' 숨기기만 참고
8. jjalterview / 스친이들 삼겹살 취향은? / 진짜 갈리는 선택형 / 사용
9. faranhama / 고구마 줄거리 많이 따 먹으면 고구마 안 달려? / 진짜 궁금한 질문 / 참고
10. ga_ggultem / 문디목딱고구마 레시피 모르는 사람 없죠?! / 먹는 법형 / 사용(밥·라면 곁들임)
11. smart.berry.farm / 오늘두 상큼달달한 딸기 수확 중 / 수확 현장 실황 / 사용(하우스 영상)
12. sandle._.hae / 농부의 꽃다발 (냉이) / 감성 장면형 / 참고
13. goldfarm0503 / 봄에 바쁜 농부가 일 지휘합니다 / 농장 일상 유머 영상 / 참고
14. ssunnypong / 안녕? 난 쌈녀라고 해 (싸움 no, 쌈채소 ok) / 말장난 자기소개 / 참고
15. arbo_farm / 스레드 하면서 소농가들과 소통하고 있어 / 관계형 / 참고
16. comegoods / 누구는 스레드에서 판매글 쓰지 마라더라고 / 판매 고민 공감형 / 참고(사실 범위 안에서만)
17. farm_papa_ / 진짜 속상하네... 어떻게 하면 알릴 수 있지? + 좋아요 부탁 / 감정 호소+미끼 / 금지(좋아요 구걸)
18. good_farm1000 / 큰일이야 ㅠㅠ 가격을 내렸어 / 감정 호소+가격 / 금지(가격·할인)
19. ddong_jaengi1 / 농사는 결국 수확이 말해준다 (수확량 수치) / 후기·수치형 / 금지(수치·후기 지어내기)
20. woo_chang111 / 내과의사가 삼겹살집에서 회식을 한다면?? / 전문가 상황형 / 금지(건강 표현)
21. mabellebeauty_tarotsaju / 스레드에서 맨날 속아도 사과 사진에 반해 5킬로 주문 / 소비자 글: 사진이 구매를 부름 / 첫 장 사진 신경 쓰는 근거
22. kim_sueun / 고구마를 구웠어 주문한 고구마... / 구매자 후기 장면 / 우리가 쓰면 지어내기, 금지
23. jakmok.tv (답글) / 스친이 건강한 맛 좋아하구나! 수확 직후 발송 / 댓글에서 산지 발송 강조 / 사장님 댓글 답글용으로 참고
24. iam_eokjun / 광고비 없이 쓰레드에서 판매 / 사진·영상 후킹이 중요하다는 경험담 / 9장 캐러셀 유지 근거

### 같이 본 분석 글
1. 오픈애즈 11/30 '조회수는 나오는데 왜 안 팔릴까': 상품명을 지워도 어디에나 붙는 공감 글은 안 팔림. 한 글에 한 가지 불편(사용 상황)을 깊게. 칼럼의 가상 비교에서 사용 상황 글이 조회는 적어도 주문율이 높았음(가상 수치라고 명시됨).
   → 우리 글에 '고기 먹다 느끼해질 때', '라면에 곁들일 것' 같은 사용 상황을 하나씩 박음.

### 12/9~12/12 첫 줄 수정 (결재 3차 반영)
1. 12/9 07:20 이 글 보이시나요 → 와사비나 들어본 치니 있어?? (낯선 이름 질문형, 1번)
2. 12/9 21:00 삼겹살 vs 목살 유지(갈리는 선택형, 8번), '사장은 못 골랐어요' → '정답은 없어요'
3. 12/10 07:20 하우스 문 열면 → 밖은 한겨울인데 하우스 안은 이렇게 초록이에요 (현장 실황 11번, 인스타 12/9 하우스 글·주간 테마와 연결)
4. 12/10 21:00 라면 → 겨울 밤 라면 끓이는 치니 (조건형 4번 + 먹는 법 10번)
5. 12/11 07:20 경고형 → 쌈채소 고를 때 이 두 개만 보면 돼요 (고르는 기준형 3번), 첫 장 d4_1 세척 사진
6. 12/11 21:00 쌈파 vs 그냥파 → 몇 점 먹고 입이 느끼해질 때 있지?? (불편 콕 집기, 오픈애즈)
7. 12/12 07:20 주말 약속 → 고기 약속 잡히면 쌈채소 담당은 누가 해?? (상황 부르기, 주말 배송 약속 표현 제거)
8. 12/12 21:00 이름 맞히기 → 쌈 싸 먹는 채소인데 끝맛이 와사비처럼 찡하다면?? (빗대기형 2번)

### 출처
https://www.threads.com/@honey_sweet_farm/post/DXRiNDhk6Kk
https://www.threads.com/@farmoni_dreamfarmer2010/post/DBgJbM6TTgp
https://threads.com/@bu_sa_sorry/post/DWnsTmwk_62
https://www.threads.com/@healty_fourseasonsmarket/post/DafmLu1j4Ks
https://www.threads.com/@witchsjam/post/DA3zaUkTCZP
https://www.threads.com/@p_pp_each_s/post/DZPvxeUk06L
https://www.threads.com/@nayana.moongi/post/DXB0zuIEWFn
https://www.threads.com/@jjalterview/post/DIbGZRaR4w2
https://www.threads.com/@faranhama/post/Dar-24kEjtS
https://www.threads.com/@ga_ggultem/post/DUMqE-dks2f
https://www.threads.com/@smart.berry.farm/post/DZOS-OMknvO
https://www.threads.com/@sandle._.hae/post/DTtwiN5kh7x
https://www.threads.com/@goldfarm0503/post/DW73E-8kpQg
https://www.threads.com/@ssunnypong/post/DJjKL-JSabs
https://www.threads.com/@arbo_farm/post/DaZORqRma8w
https://www.threads.com/@comegoods/post/DQBxksGER6D
https://www.threads.com/@farm_papa_/post/DbSyduhHQtw
https://www.threads.com/@good_farm1000/post/DTIEvOOkU9I
https://www.threads.com/@ddong_jaengi1/post/DaRvM5AD7Zv
https://www.threads.com/@woo_chang111/post/DHqJW5RPTKL
https://www.threads.com/@mabellebeauty_tarotsaju/post/Dei5NCIH9Zi
https://www.threads.com/@kim_sueun/post/DSTaditEk2L
https://www.threads.com/@jakmok.tv/post/DIsrollJDTF
https://www.threads.com/@iam_eokjun/post/DDd-NejPBYN
https://www.openads.co.kr/content/contentDetail?contsId=21470

## 2026-12-08 3차 보강: 반응 유도 미끼형 첫 줄 (팀장 요청 214500, 사장님 "미끼 문구도 같이 조사")

### 메타 기준 (확인한 것만)
1. 페이스북 공식 발표(2017-12): 좋아요·공유·태그·댓글·투표를 시키는 글("양자리면 좋아요 눌러" 같은)을 노출에서 낮추고, 이런 글을 반복하는 페이지는 더 강하게 낮춤. 예외: 도움·조언·추천을 요청하는 글은 영향 없음.
2. 쓰레드 책임자 모세리(2024-10): 쓰레드에 미끼 글이 늘어 통제 중이라고 밝힘. 모든 답글이 좋은 신호는 아니라고 함. 쓰레드용 세부 기준은 공개된 게 없음(메타 투명성 센터 미끼 페이지는 본문을 열지 못해 확인 못 함).
3. 마케팅 업체 글(1kreach 등)의 "억제되는 문구 목록·도달 몇 % 감소"는 메타 공식 출처가 없어 참고만 함.

### 쓰레드에서 찾은 미끼형 사례 (반응 수는 모두 확인 불가)
1. p_pp_each_s / 혹시 사과 좋아하는 사람 있어? ... 다들 내리다가 이 글 보면 좋아요 한 번만 눌러줘 / 좋아요 요청
2. farm_papa_ / 진짜 속상하네... 고구마 좋아하는 스친들 있으면 좋아요 한 번씩만 부탁해 / 감정 호소+좋아요 요청
3. good_farm1000 / 큰일이야 가격을 내렸어... 사과 좋아하는 스치니 있다면 하트라도 부탁해 / 가격+하트 요청
4. foodlab_kr / 스친이들 네임드 과일 리스트... 지금 바로 저장해!! / 저장 요청(실제 정보 목록이 있는 글)
5. witchsjam / 단감 좋아하는 스치니들 혹시 있어? ... [농장정보 댓글에..] / 정보를 댓글로 미루기
6. note.and_ (답글) / 스치니 글이 나한테 닿았어! / '이 글 보이면·닿으면' 알고리즘 문화
7. masigguma__ (레퍼런스, reference/masigguma.md) / 이 글 보이시나요·끝까지 봐줘 류 / 알고리즘 유도
8. 우리 계정 12/6 21:00 / 이 글 끝까지 봐줘, 끝까지 봤으면 운명이야 / 알고리즘 유도 (이미 게시됨)

### 판단: 피할 표현과 쓸 만한 변형
피할 표현 (메타 기준 1에 바로 걸리거나 우리 금지 규칙과 겹침)
1. 좋아요·하트 눌러줘, 공유해줘, 친구 태그해 (좋아요 구걸은 원래 금지)
2. 이 글 보이시나요, 보이면 운명, 끝까지 봐줘 (내용과 상관없는 알고리즘 유도)
3. 댓글로 A/B 적어줘, 댓글에 OO 쓰면 (투표·댓글 시키기)
4. 정보가 없는데 저장해 (저장 요청은 실제 쓸모 있는 정보 글에서만, 그래도 문구로 시키지 않음)

쓸 만한 변형 (메타 예외·공통 분석과 맞음)
1. 진짜 의견이 갈리는 질문으로 끝내기: "치니는 어느 쪽이야??" (댓글로 쓰라고 시키지 않음)
2. 경험 묻기: "라면에 김치 말고 곁들여본 거 있어??"
3. 추천·조언 요청(메타 예외): "고기 쌈 조합 치니들 추천 있어?"
4. 조건형 부르기: "고기 굽다 입이 느끼해지는 치니" (특정 상황인 사람을 부름)
5. 정보형은 저장하라는 말 없이 내용으로: "쌈채소 고를 때 이 두 개만 보면 돼요"

### 결론 (사장님 결재로 정함)
1. 미끼형은 쓰지 않는 쪽을 제안. 근거: 메타가 공식적으로 노출을 낮추는 유형이고 반복하면 계정 전체가 불리해짐, 우리 자료로는 미끼형이 더 잘 된다는 숫자를 확인할 수 없음.
2. 3차 결재 8건 미끼 문구 0개. 12/9 21:00 답글 "댓글로 알려줘"는 투표 시키기로 읽힐 수 있어 "치니는 어느 쪽이야??"로 바꿈.
3. 보류 중 12/14 21:00 "댓글로 맞혀봐", 12/22 21:00 "댓글로 원픽 알려줘"는 다음 묶음 결재 때 같은 방식으로 고침.

### 출처
https://about.fb.com/news/2017/12/news-feed-fyi-fighting-engagement-bait-on-facebook/
https://tech.yahoo.com/general/articles/meta-promises-fix-threads-engagement-175201998.html
https://businessinsider.in/tech/news/metas-head-of-threads-shares-advice-about-how-and-when-to-post-as-the-debate-swirls-around-engagement-bait/amp_articleshow/114227410.cms
https://transparency.meta.com/features/approach-to-ranking/content-distribution-guidelines/engagement-bait/
https://1kreach.com/blog/engagement-bait-2026-prompts-platforms-suppress-still-working
https://www.threads.com/@p_pp_each_s/post/DZPvxeUk06L
https://www.threads.com/@farm_papa_/post/DbSyduhHQtw
https://www.threads.com/@good_farm1000/post/DTIEvOOkU9I
https://www.threads.com/@foodlab_kr/post/DbP5tqjCXsr
https://www.threads.com/@witchsjam/post/DA3zaUkTCZP
https://www.threads.com/@note.and_/post/Db4NF6mE3Ns

## 2026-12-08 3차 보강 추가 (21:5x, 같은 시간 두 근무가 겹쳐 중복 없이 빠진 것만 덧붙임)

### 반응 수가 확인된 유일한 미끼형 사례
1. masigguma__ 10/28 07:18 '안녕하세요 이 글 보이시나요? / 보이셨으면 고구마 좋아하는 겁니다': 좋아요 232, 댓글 219, 조회 5.3천(50개 중 6위, reference/masigguma.md 직접 수집 수치).
2. 같은 계정 상위 10개 중 조회수가 가장 낮음(나머지 9.1천~4.8만). 좋아요·댓글은 기존 팔로워에게서 나왔지만 새 사람에게 퍼지는 힘은 약했을 가능성. 표본 1개라 단정은 못 하지만 '미끼형이 더 퍼진다'는 근거는 우리 자료에 없음 → 미끼형 미사용 제안을 뒷받침.

### 먹거리 계정 저장 요구형 사례 추가 (반응 수 확인 불가)
1. captain_orange_kobi / 반찬 레시피 30가지... 꼭 저장해라... 관람료는 하트하나 / 저장+하트 요구 → 피함
2. v_huuu_iony / 이게 소시지야 스테이크야? ... 무조건 저장해둬! / 정체 묻기 첫 줄은 참고, 저장 요구는 피함
3. wtable_official / 많이 저장해주신 레시피... 레시피는 답글에, 저장해뒀다가 해먹어봐 / 내용 먼저, 끝에 가벼운 권유 → 미끼 정도 약함
4. narang_eat / 고기가 느끼하다고? 그게 뭔데 ... / 상황형 첫 줄이 우리 와사비나 지점(고기 느끼함)과 같음 → 12/11 저녁 첫 줄 방향 뒷받침

### 출처
https://www.threads.com/@captain_orange_kobi/post/DdBl2dQkxKb
https://www.threads.com/@v_huuu_iony/post/DW-6SOykgQ3
https://www.threads.com/@wtable_official/post/DKDo__eTxv7
https://www.threads.com/@narang_eat/post/Dae-nYskfr6

## 2026-12-08 4차: 다른 계정 글을 참고하는 기준 (사장님 213931·214007 "제 계정만 말고 다른 애들 것도 참고")

### 지금까지 본 계정
1. 판매 계정 masigguma__ 글 50개(reference/masigguma.md, 반응 수 직접 수집)
2. 3차 조사표의 농산물·먹거리·쌈채소 계정 24곳 + 미끼형 사례 계정들 + 3차 보강 4곳
3. 이번에 더 본 고기·쌈 관련 계정 4곳 (반응 수 확인 불가)
   1. captain_orange_kobi / 고깃집에서 쌈을 싸 먹는 이유는 몰래 고기를 더 먹기 위해서다 / 쌈 먹는 습관을 비트는 유머 한 줄 → 와사비나 글의 '쌈 싸는 이유' 유머 첫 줄로 참고
   2. han_onstage / 온라인으로 고기 사는 스친 있어?? 추천할 곳 알려줄 수 있어? / 진짜 추천 요청형(메타가 예외로 보는 '조언·추천 요청') → '고기 먹을 때 쌈채소 뭐 곁들여?' 같은 진짜 질문으로 참고
   3. seokaram1006 / 고기에 진심이라 손님 입장에서 먹는다고 생각하고 만든다 / 만드는 사람의 기준 고백형 → 우리 사실(주문량만큼 그날 수확) 안에서만 참고
   4. zero_bok_ / 양념 구이에 쌈 채소 곁들이면 / 먹는 장면 묘사형 → 사진 첫 장(d6 삼겹살 쌈)과 짝지어 참고

### 다른 계정 글을 볼 때 확인할 것 (오픈애즈 칼럼 2편 정리)
1. 문장 모양(짧은 줄·반말·질문 끝)이 아니라 왜 반응했는지: 어떤 불편·상황을 건드렸는지 적는다.
2. 누가 반응했는지: 우리 손님(고기 굽는 집, 자취 라면, 쌈채소 사는 사람)과 같은 사람인지 본다.
3. 댓글의 질: 'ㅋㅋ 인정'만 많은지, 경험·질문이 달렸는지. 칼럼 예시(가상)에서 조회가 같아도 경험·질문 댓글이 많은 글이 문의로 이어짐.
4. 우연 요인: 시기, 큰 계정 인용 등 같이 바뀐 것을 빼고 본다.
5. 글 하나로 결론 내지 말고 비슷한 목적의 글 여러 개를 묶어 공통점을 본다.

### 우리 글에 적용
1. 매주 다른 계정 글 10개 이상을 새로 모아 이 파일에 추가하고, '건드린 상황 / 반응한 사람 / 댓글 질'을 적는다.
2. 우리 글 반응은 인사이트 권한이 없어 숫자로 못 봄. 사장님이 쓰레드 인사이트 토큰을 주시면 우리 글 vs 다른 계정 유형을 숫자로 비교 가능(제안).

### 출처
https://www.threads.com/@captain_orange_kobi/post/DZwj_mPk4g5
https://www.threads.com/@han_onstage/post/DEocAY8PhbU
https://www.threads.com/@seokaram1006/post/DCbsBKJvSUq
https://www.threads.com/@zero_bok_/post/DX6FcNRkaGl
https://www.openads.co.kr/content/contentDetail?contsId=21245
https://www.openads.co.kr/content/contentDetail?contsId=21351
