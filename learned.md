# 배운 범위 (챕터 01~72, 2026-12-04 기준)

챕터 번호를 말할 때는 줄 맨 앞 '챕터 N'의 숫자를 그대로 써요.

## 배운 것
- 챕터 01 터미널 기초 (터미널): pwd ls cd mkdir rm
- 챕터 02 Git 기본 흐름 (Git): add commit push pull clone
- 챕터 03 Git 브랜치와 협업 (Git): branch checkout merge reset Pull Request
- 챕터 04 Git diff로 확인하기 (Git): diff diff --staged show .gitignore
- 챕터 05 VS Code Git Graph로 기록 보기 (Git): Git Graph 확장, HEAD, origin/main
- 챕터 06 팀 레포에서 같이 작업하고 충돌 풀기 (Git): Collaborator 초대, pull, 충돌 해결, PR
- 챕터 07 커밋 전 변경 취소하기와 잠깐 보관하기 (Git): restore restore --staged stash stash pop
- 챕터 08 갈라진 기록 합치는 방법 비교하기 (Git): merge --no-ff rebase merge --squash pull 설정
- 챕터 09 uv로 파이썬 시작하기 (파이썬): uv init uv run uv add uv remove uv sync
- 챕터 10 VS Code에서 Jupyter 노트북 쓰기 (파이썬): Shift+Enter, 마크다운 셀, Restart, type()
- 챕터 11 터미널에서 GitHub 다루기 (gh) (GitHub): gh auth login gh repo create gh repo clone gh pr create
- 챕터 12 파이썬 기초 1 (변수, 타입, 연산) (파이썬): = type() // % and
- 챕터 13 파이썬 기초 2 (문자열, 리스트, for) (파이썬): word[0:2] f-string [ ] append for
- 챕터 14 파이썬 기초 3 (in, 2차원 리스트) (파이썬): in not in scores[1][2] len(scores[0])
- 챕터 15 파이썬 기초 4 (딕셔너리) (파이썬): {키: 값} menu["latte"] get del items()
- 챕터 16 파이썬 기초 5 (집합) (파이썬): set() add discard \| & -
- 챕터 17 제어문 1 (조건문 if) (파이썬): if elif else and not in
- 챕터 18 제어문 2 (반복 제어 while, break) (파이썬): range() enumerate() while break continue
- 챕터 19 함수 1 (정의, 매개변수, return) (파이썬): def 이름() 매개변수 return None
- 챕터 20 함수 2 (기본값, 지역 변수와 전역 변수) (파이썬): size="M" 키워드 인자 지역 변수 global x = f(x)
- 챕터 21 함수 3 (lambda, map, filter) (파이썬): lambda x: x + 10 map filter list(map(...))
- 챕터 22 정렬과 sorted, max, min 제대로 쓰기 (파이썬): sorted(key=) sort() reverse=True max(d, key=d.get) default=
- 챕터 23 리스트 컴프리헨션 (파이썬): [x for x in xs] if if else {k: v for ...} {x for ...}
- 챕터 24 클래스 1 (붕어빵 틀과 붕어빵) (파이썬): class Bread: __init__ self.flavor def intro(self):
- 챕터 25 클래스 2 (`__str__`과 `__repr__`) (파이썬): __str__ __repr__ str() repr() sorted(key=lambda b: b.price)
- 챕터 26 클래스 3 (상속과 클래스 변수) (파이썬): Bread.shop class Dog(Animal): super().__init__() isinstance()
- 챕터 27 클래스 4 (캡슐화) (파이썬): self._stamps self.__password get_password() @property @password.setter
- 챕터 28 미니 프로젝트: 장바구니 (들여쓰기, items, 모듈) (파이썬): for p, q in d.items(): import product from product import Product import coupon as cp if __name__ == "__main__":
- 챕터 29 Docker 1 (컨테이너 실행하기) (Docker): docker pull nginx docker run -d --name web -p 8080:80 nginx docker ps -a docker stop web docker rm web
- 챕터 30 Docker 2 (컨테이너 안에 들어가기, 볼륨, compose) (Docker): docker exec -it web bash -v cafe-html:/usr/share/nginx/html -v ./site:/usr/share/nginx/html docker volume ls docker compose up -d
- 챕터 31 nginx 기초 (웹 서버와 리버스 프록시) (Docker): curl localhost/menu/ location / { root ...; } proxy_pass http://menu/; docker exec cafe-web-1 nginx -t docker exec cafe-web-1 nginx -s reload
- 챕터 32 데이터베이스 기초 (표, 타입, 기본 키, SQL 맛보기) (데이터베이스): CREATE DATABASE cafe; CREATE TABLE orders (...); INSERT INTO orders VALUES (...); SELECT * FROM orders WHERE id = 2; USE cafe; / \c cafe
- 챕터 33 Docker 3 (MySQL 컨테이너) (Docker): docker run -e MYSQL_ROOT_PASSWORD=… mysql:8.4 docker exec -it db mysql -u root -p CREATE DATABASE CREATE TABLE -v cafe-data:/var/lib/mysql
- 챕터 34 Docker 4 (PostgreSQL 컨테이너로 데이터베이스 쓰기) (Docker): docker run -e POSTGRES_PASSWORD=... postgres:18 docker exec -it pg psql -U postgres \l \c \dt -v pg-data:/var/lib/postgresql
- 챕터 35 Docker 5 (명령어 한눈에 보기) (Docker): docker cp shop_demo.sql my-pg:/tmp/ docker exec -i my-pg psql -U postgres < shop_demo.sql docker logs -f --tail 3 my-pg docker volume inspect pgdata docker compose config
- 챕터 36 SQL 1 (골라 보기, 고치기, 자료형) (데이터베이스): WHERE price >= 50000 ORDER BY price DESC LIMIT 3 UPDATE product SET price = 32000 WHERE id = 9 DELETE FROM product WHERE id = 8 RETURNING *
- 챕터 37 SQL 2 (제약 조건으로 표 설계하기) (데이터베이스): NOT NULL CHECK (price > 0) GENERATED ALWAYS AS IDENTITY REFERENCES member (id) ON DELETE CASCADE ALTER TABLE ... ADD CONSTRAINT
- 챕터 38 SQL 3 (조건 조합과 CASE) (데이터베이스): WHERE a AND (b OR c) CASE WHEN ... THEN ... ELSE ... END AS ORDER BY fee DESC, course_name NULLS LAST
- 챕터 39 SQL 4 (집계 함수와 GROUP BY) (데이터베이스): COUNT(*) SUM(pay_amount) ROUND(AVG(fee), 2) GROUP BY enroll_month HAVING COUNT(*) >= 18
- 챕터 40 SQL 5 (UNION과 JOIN으로 결과 합치기) (데이터베이스): UNION ALL UNION FROM enrollments e JOIN members m ON e.member_id = m.member_id LEFT JOIN ... WHERE ... IS NULL
- 챕터 41 SQL 6 (서브쿼리) (데이터베이스): WHERE fee > (SELECT AVG(fee) FROM courses) WHERE member_id IN (SELECT ...) FROM (SELECT ... GROUP BY ...) AS paid (SELECT COUNT(*) FROM members) AS 전체
- 챕터 42 SQL 7 (다른 표를 보고 넣고, 고치고, 지우기) (데이터베이스): INSERT INTO 표 (...) SELECT ... CAST(값 AS DATE) ALTER TABLE ... ADD COLUMN WHERE NOT EXISTS (SELECT 1 ...) TRUNCATE DROP TABLE
- 챕터 43 SQL 8 (트랜잭션) (데이터베이스): BEGIN; COMMIT; ROLLBACK; DELETE ... RETURNING ...; shop_demo=*#
- 챕터 44 파이썬에서 PostgreSQL 쓰기 (psycopg) (데이터베이스): uv add "psycopg[binary]" with psycopg.connect(DSN) as conn: conn.execute(SQL).fetchall() row_factory=dict_row conn.execute("... = %s", (값,))
- 챕터 45 NumPy와 pandas 맛보기 (파이썬): uv add numpy pandas np.array(리스트) spend[(조건1) & (조건2)] sort_values(by=..., ascending=False) groupby("열")["값"].sum()
- 챕터 46 데이터 정리하기 (타이타닉 전처리) (파이썬): df.isnull().sum() fillna(값) mode()[0] quantile(0.75) duplicated()
- 챕터 47 그래프 그리기와 연습 데이터 만들기 (파이썬): plt.subplots() ax.plot() plt.scatter() corr() np.random.default_rng(42) to_csv(index=False)
- 챕터 48 첫 머신러닝 모델 (선형 회귀) (파이썬): uv add scikit-learn model.fit(X, y) model.predict(표) mean_absolute_error(y, y_pred) r2_score(y, y_pred)
- 챕터 49 경사 하강법 (조금씩 고쳐 가며 직선 찾기) (파이썬): SGDRegressor(loss="squared_error", learning_rate="constant", eta0=0.01) sgd.partial_fit(X, y) history_df["mse"]
- 챕터 50 다중 선형 회귀와 ML 기초 정리 (파이썬): sns.scatterplot(ax=axes[0]) df.corr() sns.heatmap(annot=True, vmin=-1, vmax=1) X = df[["a", "b", "c"]] model.coef_
- 챕터 51 처음 보는 데이터로 채점하기 (나누기와 스케일링) (파이썬): train_test_split(X, y, test_size=0.3, random_state=42) scaler.fit_transform(X_train) scaler.transform(X_test)
- 챕터 52 사진으로 사람 맞히기 (얼굴 데이터와 KNN) (파이썬): fetch_olivetti_faces(data_home="./datasets") plt.imshow(사진, cmap="gray", vmin=0, vmax=1) KNeighborsClassifier(n_neighbors=5) model.score(X_test, y_test)
- 챕터 53 합격할 확률 구하기 (로지스틱 회귀) (파이썬): y = df["score"] >= 60 train_test_split(..., stratify=y) LogisticRegression(max_iter=1000) model.predict_proba(X)[:, 1]
- 챕터 54 웹 페이지의 뼈대 (HTML 1) (웹): <!doctype html> <meta charset="UTF-8" /> <h1>김하늘</h1> ! + Tab F5 F12
- 챕터 55 HTML 2: 글자 태그 (웹): <h1> <p> <br /> <strong> <blockquote> <code> &lt; &nbsp;
- 챕터 56 HTML 3: 링크와 이미지 (웹): <a href="about.html"> href="../index.html" target="_blank" <img src="images/me.png" alt="..." width="200" /> href="index.html#contact"
- 챕터 57 HTML 4: 목록과 표 (웹): <ul> <ol> <li> <table> <tr> <th> <td> colspan rowspan
- 챕터 58 HTML 5: 입력 폼 (웹): <form action="thanks.html"> <input type="text" name="nickname" /> <label for="email"> required
- 챕터 59 HTML 6: 의미 있는 태그로 페이지 완성하기 (웹): <header> <nav> <main> <section> <article> <aside> <footer> id="contact"
- 챕터 60 CSS 1: 글자와 색 (웹): <link rel="stylesheet"> color font-size font-weight font-family text-align background-color
- 챕터 61 CSS 2: 박스 모델로 여백과 테두리 주기 (웹): padding: 24px; margin: 0 auto; border: 2px solid #c9ced8; border-radius: 12px; max-width: 720px; box-sizing: border-box;
- 챕터 66 JS 1: 자바스크립트 시작과 값 (웹): node -v node main.js console.log(값); const let typeof ${변수} .length .includes()
- 챕터 67 JS 2: 연산과 조건 (웹): += Number() === && || ! if (조건) { } else if 조건 ? A : B switch break
- 챕터 68 JS 3: 반복문 (for, while, break, continue) (웹): for (let i = 0; i < 5; i++) { } while (조건) { } break; continue;
- 챕터 69 JS 4: 함수 (웹): function total(price, qty) { } return qty = 1 (price, qty) => price * qty setTimeout(sayDone, 2000)
- 챕터 70 JS 5: 배열과 객체로 값 묶어 쓰기 (웹): menus[0] menus.length menus.push("녹차") menus.includes("라떼") prices.map((p) => p + 500) prices.filter((p) => p >= 5000) latte.price Object.entries(latte) console.table(cart)
- 챕터 71 JS 6: 배열 다루기 2 (자르기, 정렬, 합치기, 풀어 쓰기) (웹): menus.slice(1, 3) menus.splice(1, 2) prices.sort((a, b) => a - b) cart.find((m) => m.price >= 5000) prices.reduce((s, p) => s + p, 0) [...a, ...b] const [x, y] = xs;
- 챕터 72 JS 7: JSON으로 데이터 저장하고 주고받기 (웹): JSON.stringify(latte) JSON.stringify(latte, null, 2) JSON.parse(text) fs.writeFileSync("menu.json", text) fs.readFileSync("menu.json", "utf8")

## 수업에서 배운 것 (교안 챕터는 아직 없음)
- JavaScript 함수 표현식(const f = function () { }), 화살표 함수와 콜백 함수 더 쓰기 (2026-12-03 수업)
- JavaScript 호이스팅(function 선언을 위에서 부르기, var와 let, const의 차이) (2026-12-03 수업)
- JavaScript 삼항 연산자 조건 ? A : B (2026-12-03 수업)
- JavaScript 배열의 다양한 기능(메서드 모음) (2026-12-03 수업)
- JSON, 직렬화(JSON.stringify)와 역직렬화(JSON.parse) (2026-12-03 수업)
- JavaScript 객체({ 키: 값 }) (2026-12-03 수업)
- JavaScript DOM(document.querySelector로 요소 찾기, textContent와 classList로 화면 바꾸기, 요소 만들어 붙이기) (2026-12-04 수업)
- JavaScript 이벤트(addEventListener로 클릭, 입력, 제출에 반응하기) (2026-12-04 수업)
- JavaScript 예외 처리(try, catch, finally, throw new Error()로 오류 만들기) (2026-12-04 수업)
- JavaScript 펼치기 ...(배열과 객체 펼치기, 복사, 이어 붙이기) (2026-12-04 수업)
- JavaScript 옵셔널 체이닝 ?.과 null 병합 연산자 ?? (2026-12-04 수업)
- JavaScript 동기와 비동기(setTimeout, 콜백, Promise, async와 await) (2026-12-04 수업)

## 아직 안 배운 것 (배우는 챕터)
- flex와 grid (미정)
- 반응형 화면(미디어 쿼리) (미정)
- JavaScript 클래스(class, constructor, new)와 this 자세히(콜백 안의 this 등) (미정)
- 파이썬 try/except 예외 처리 (미정)
- 타입 힌트 (미정)
- 제너레이터와 yield (미정)
- 파이썬 async와 await (미정)
- dataclass, classmethod, staticmethod (미정)
- *args와 **kwargs (미정)
- 재귀 함수 (미정)
- Dockerfile과 docker build (미정)
- 서비스 여러 개인 compose의 네트워크와 .env (미정)
- FastAPI로 서버 켜기(uvicorn) (미정)
- ORM(SQLAlchemy 등) (미정)
- SQL 인덱스와 실행 계획 (미정)
- git rebase 고급 사용 (미정)
- GitHub Actions (미정)
- React와 프론트엔드 프레임워크 (미정)

이 목록에 없는 문법과 도구는 아직 안 배운 것으로 봐요.
