import hashlib
import secrets
from datetime import timedelta

from app.core.ai_disclosure import AI_TRAINING_DISCLAIMER, disclose_ai_content
from app.core.errors import require
from app.core.security import new_id, utcnow
from app.db import share_repository as repo
from app.db.models import Interview, User
from app.db.repository import owned
from app.modules.billing.service import BillingService
from app.modules.shared import Service

QUESTIONS = (
    ("离职", "如果被问到离开上一份工作的原因，如何真实、得体地说明求职动机与职业规划？"),
    ("离开", "如果被问到离开上一份工作的原因，如何真实、得体地说明求职动机与职业规划？"),
    ("自我介绍", "请用两分钟介绍你的职业方向、核心能力，以及与目标岗位相关的经验。"),
    ("职业规划", "你会如何规划未来三年的职业发展，并验证自己的成长方向？"),
    ("沟通", "团队对方案产生分歧时，你会如何澄清目标、推进讨论并达成共识？"),
    ("redis", "Redis 缓存与数据库双写如何保证一致性？请说明失败重试、并发更新与方案取舍。"),
    ("mysql", "如何定位并优化一条慢 SQL？请说明执行计划、索引选择与验证方法。"),
    ("api", "如何设计 RESTful API 的版本管理策略，同时保证客户端兼容性？"),
    ("java", "如何排查 Java 服务的高延迟和内存持续增长问题？"),
    ("python", "Python 服务遇到并发瓶颈时，如何定位问题并选择线程、进程或异步方案？"),
    ("react", "如何定位 React 页面渲染性能问题，并验证优化效果？"),
    ("测试", "如何为一个订单支付功能设计测试方案？请覆盖异常、并发、幂等和自动化验证。"),
    ("项目", "请以一个通用系统为例，说明如何拆解需求、选择技术方案并验证交付效果。"),
    ("架构", "如何设计一个高并发服务？请说明容量评估、限流、容错与一致性的权衡。"),
)
DEFAULT_QUESTION = (
    "面对一个目标尚不明确且时间有限的任务，你会如何澄清需求、拆解工作、识别风险并验证交付结果？"
)
WELCOME_OFFER = "注册送3次通用面试权益"
SHARE_COPY = {
    "INVITE": (
        "面试怕被追问？先和AI练一场",
        "简历上的经历，面试时怎么讲清楚？围绕目标岗位和经历，练回答、接追问，答完再看复盘建议。",
    ),
    "REPORT": (
        "我的AI面试复盘来了，你也来练一场？",
        "哪些回答讲清楚了，哪些还值得展开？我刚完成了一场AI模拟面试，也邀请你来练练自己的表达。",
    ),
    "CHALLENGE": (
        "这道面试题，你能接住几轮追问？",
        "别只在心里想答案。说清思路，接住AI的追问，答完查看复盘建议。换作是你，会怎么答？",
    ),
    "BANK": (
        "大厂面试题，先来实战答一遍",
        "看过答案，不如亲自答一遍。从这道题开始，练思路、练表达，再看看AI会怎么追问。",
    ),
    "ACHIEVEMENT": (
        "面试表达靠练习，一起来打卡？",
        "把脑海里的思路，练成能说清楚的回答。这是我的面试练习记录，邀请你一起积累进步。",
    ),
    "HELP": (
        "这道面试题，帮我看看怎么答更清楚？",
        "同一道题，也许你有不同的思路。来看看题目，给我一点建议，也可以自己试着答一遍。",
    ),
}


def share_title(value, scene=None):
    value = SHARE_COPY.get(scene, (value, ""))[0]
    return value if WELCOME_OFFER in value else f"{WELCOME_OFFER}｜{value}"


class ShareService(Service):
    def public(self, token):
        row = repo.get_link(self.db, token)
        snapshot = disclose_ai_content(self.decrypt_json(row["snapshot_encrypted"]))
        # Decorate legacy snapshots on read too; no historical data rewrite.
        snapshot["title"] = share_title(snapshot["title"], row["scene"])
        snapshot["description"] = SHARE_COPY.get(row["scene"], SHARE_COPY["INVITE"])[1]
        snapshot["welcome_offer"] = WELCOME_OFFER
        return {
            "token": token,
            "scene": row["scene"],
            "expires_at": row["expires_at"].isoformat(),
            **snapshot,
        }

    def create(self, data, key):
        BillingService(self.rt, self.db, self.uid).lock_user()

        def once():
            from app.modules.growth.service import GrowthService

            user = self.db.get(User, self.uid)
            snapshot = {
                "brand": "天天AI面试",
                "title": SHARE_COPY["INVITE"][0],
                "disclaimer": AI_TRAINING_DISCLAIMER,
            }
            invitation = GrowthService(self.rt, self.db, self.uid).invitation().code
            snapshot["invite_code"] = invitation
            source_id, question = None, None
            if data.scene in ("REPORT", "CHALLENGE", "HELP"):
                require(data.interview_id, "SHARE_SOURCE_REQUIRED", "请选择本人的面试记录", 422)
                interview = owned(self.db, Interview, data.interview_id, self.uid)
                require(not interview.deleted_at, "RESOURCE_NOT_FOUND", "面试不存在", 404)
                source_id = interview.id
                if data.scene == "REPORT":
                    report = repo.report(self.db, interview.id)
                    require(
                        report and interview.status == "COMPLETED",
                        "SHARE_REPORT_NOT_READY",
                        "报告尚未生成完成",
                        409,
                    )
                    content = self.decrypt_json(report.content_encrypted)
                    snapshot["mock"] = content.get("is_mock", False)
                    if data.show_score:
                        snapshot["score"] = report.overall_score
                    if data.show_dimensions:
                        safe_names = {
                            "岗位相关性",
                            "结构逻辑",
                            "案例证据",
                            "表达清晰度",
                            "技术能力",
                            "表达能力",
                            "逻辑思维",
                            "项目经验",
                            "技术准确性",
                            "分析思路",
                            "专业深度",
                            "实践应用",
                            "边界与权衡",
                            "表达结构",
                            "岗位匹配度",
                            "沟通表达",
                            "专业能力",
                            "问题解决",
                        }
                        snapshot["dimensions"] = [
                            {"name": d["name"], "score": d["score"]}
                            for d in content.get("dimensions", [])
                            if d.get("name") in safe_names
                        ]
                else:
                    turn = repo.turn(self.db, data.turn_id)
                    require(
                        turn and turn.interview_id == interview.id, "RESOURCE_NOT_FOUND", "题目不存在", 404
                    )
                    # Never publish a raw personalized prompt. Map only to fixed
                    # generic scenarios, with a preview before sending.
                    raw = (turn.competency + " " + self.rt.security.decrypt(turn.question_encrypted)).lower()
                    question = next((text for word, text in QUESTIONS if word in raw), DEFAULT_QUESTION)
                    snapshot.update(question=question, generalized=True)
            elif data.scene == "BANK":
                from app.db import question_practice_repository as practice
                from app.modules.question_practice.service import QuestionPracticeService

                svc = QuestionPracticeService(self.rt, self.db, self.uid, self.rid)
                svc.require_position(data.position_code)
                source = practice.eligible_question(
                    self.db, data.question_id, data.company_id, data.position_code
                )
                require(source, "QUESTION_NOT_AVAILABLE", "题目未上线或岗位不匹配", 404)
                quota = svc.entitlements().view()
                first, visible = practice.trial_window(
                    self.db, data.position_code, quota["base_limit"] + quota["reward_unlocks"]
                )
                require(
                    quota["unlimited"] or (data.company_id == first and data.question_id in visible),
                    "QUESTION_VIP_REQUIRED",
                    "请先解锁此题",
                    403,
                )
                source_id, question = data.question_id, source["question_text"]
                snapshot.update(
                    question=question,
                    question_id=data.question_id,
                    company_id=data.company_id,
                    position_code=data.position_code,
                )
            elif data.scene == "ACHIEVEMENT":
                progress = repo.growth(self.db, self.uid)
                require(
                    progress["interviews"] > 0, "SHARE_NO_ACHIEVEMENT", "完成首次面试后可分享成长记录", 409
                )
                if not data.show_score:
                    progress.pop("first_score")
                    progress.pop("latest_score")
                snapshot.update(growth=progress)
            if data.show_nickname:
                snapshot["nickname"] = user.nickname
            if data.scene == "REPORT":
                snapshot["challenge_title"] = "邀请好友挑战同类面试题"
            snapshot["title"] = share_title(snapshot["title"], data.scene)
            snapshot["description"] = SHARE_COPY[data.scene][1]
            snapshot["welcome_offer"] = WELCOME_OFFER
            token = secrets.token_urlsafe(18)
            repo.insert(
                self.db,
                "share_links",
                id=new_id(),
                user_id=self.uid,
                token=token,
                scene=data.scene,
                source_id=source_id,
                snapshot_encrypted=self.encrypt_json(snapshot),
                question_hash=hashlib.sha256(question.encode()).hexdigest() if question else None,
                status="ACTIVE",
                expires_at=utcnow() + timedelta(days=30),
            )
            self.audit("SHARE_CREATED", token)
            return {
                **self.public(token),
                "path": "/pages/share/index?s=" + token,
                "web_url": self.rt.settings.web_base_url.rstrip("/") + "/shared/" + token,
            }

        return self.idem("share:create", key, data.model_dump(), once)

    def visit(self, token, visitor):
        row = repo.get_link(self.db, token, lock=True)
        digest = self.rt.security.identity_hash("share-visitor:" + visitor)
        visit = repo.unique_visit(self.db, row["id"], digest)
        if not visit:
            identifier = new_id()
            repo.insert(self.db, "share_visits", id=identifier, share_id=row["id"], visitor_hash=digest)
        else:
            identifier = visit["id"]
        return {"visit_id": identifier}

    def claim(self, token, data):
        BillingService(self.rt, self.db, self.uid).lock_user()
        link = repo.get_link(self.db, token)
        visit = repo.visit(
            self.db, data.visit_id, self.rt.security.identity_hash("share-visitor:" + data.visitor_id)
        )
        require(
            visit and visit["share_id"] == link["id"] and visit["created_at"] >= utcnow() - timedelta(days=7),
            "SHARE_VISIT_INVALID",
            "分享归因凭证已失效",
            409,
        )
        require(
            not visit["user_id"] or visit["user_id"] == self.uid,
            "SHARE_VISIT_INVALID",
            "此访问记录已关联其他账号",
            409,
        )
        repo.update(self.db, "share_visits", visit["id"], user_id=self.uid, updated_at=utcnow())
        user = self.db.get(User, self.uid)
        if user.created_at >= visit["created_at"] and user.created_at <= visit["created_at"] + timedelta(
            days=7
        ):
            self.convert("REGISTER", self.uid)
        return {"attributed": link["user_id"] != self.uid}

    def convert(self, event, resource_id):
        # Callers hold the user lock. Only verified business transitions call this.
        if repo.conversion_exists(self.db, self.uid, event):
            return
        share_id = repo.attribution(self.db, self.uid)
        if share_id:
            repo.insert(
                self.db,
                "share_conversions",
                id=new_id(),
                share_id=share_id,
                user_id=self.uid,
                event=event,
                resource_id=resource_id,
            )

    def on_interview(self, row):
        earlier = repo.earlier_interview(self.db, self.uid, row.id)
        if not earlier:
            self.convert("FIRST_INTERVIEW", row.id)

    def on_paid(self, order):
        earlier = repo.earlier_payment(self.db, self.uid, order.id)
        if not earlier:
            self.convert("FIRST_PAYMENT", order.id)

    def revoke(self, token):
        row = repo.owned_link(self.db, token, self.uid, available=False)
        repo.update(
            self.db, "share_links", row["id"], status="REVOKED", snapshot_encrypted="", updated_at=utcnow()
        )
        return {"revoked": True}

    def reply(self, token, data):
        row = repo.get_link(self.db, token, lock=True)
        require(row["scene"] == "HELP", "SHARE_INVALID_SCENE", "此分享不接受求助建议", 409)
        digest = self.rt.security.identity_hash("share-visitor:" + data.visitor_id)
        current = repo.reply(self.db, row["id"], digest)
        if current:
            repo.update(
                self.db,
                "share_replies",
                current,
                content_encrypted=self.encrypt_json({"text": data.content}),
                updated_at=utcnow(),
            )
        else:
            repo.insert(
                self.db,
                "share_replies",
                id=new_id(),
                share_id=row["id"],
                visitor_hash=digest,
                content_encrypted=self.encrypt_json({"text": data.content}),
            )
        return {"submitted": True}

    def manage(self, token):
        row = repo.owned_link(self.db, token, self.uid)
        notes = repo.replies(self.db, row["id"])
        return {
            "replies": [
                {
                    "text": self.decrypt_json(note["content_encrypted"])["text"],
                    "created_at": note["created_at"],
                }
                for note in notes
            ]
        }
