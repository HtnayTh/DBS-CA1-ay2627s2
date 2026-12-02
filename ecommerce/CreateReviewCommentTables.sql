-- ============================================================
-- ST0525 Database Systems CA1
-- Additional database tables for reviews and comments
--
-- Prerequisite: Original ecommerce database restored.
-- The original five table schemas must remain unchanged.
-- ============================================================

BEGIN;

-- ============================================================
-- 1. Review
-- ============================================================

CREATE TABLE public.review (
    id SERIAL,
    member_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    rating INTEGER NOT NULL,
    review_text TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_review
        PRIMARY KEY (id),

    CONSTRAINT fk_review_member
        FOREIGN KEY (member_id)
        REFERENCES public.member (id),

    CONSTRAINT fk_review_product
        FOREIGN KEY (product_id)
        REFERENCES public.product (id),

    CONSTRAINT uq_review_member_product
        UNIQUE (member_id, product_id),

    CONSTRAINT chk_review_rating
        CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT chk_review_text
        CHECK (review_text ~ '[^[:space:]]'),

    CONSTRAINT chk_review_timestamps
        CHECK (updated_at >= created_at)
);

-- ============================================================
-- 2. Comment
-- ============================================================

CREATE TABLE public.comment (
    id SERIAL,
    review_id INTEGER NOT NULL,
    member_id INTEGER NOT NULL,
    parent_comment_id INTEGER,
    comment_text TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT pk_comment
        PRIMARY KEY (id),

    CONSTRAINT fk_comment_review
        FOREIGN KEY (review_id)
        REFERENCES public.review (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_comment_member
        FOREIGN KEY (member_id)
        REFERENCES public.member (id),

    CONSTRAINT uq_comment_id_review
        UNIQUE (id, review_id),

    CONSTRAINT fk_comment_parent
        FOREIGN KEY (parent_comment_id, review_id)
        REFERENCES public.comment (id, review_id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_comment_parent
        CHECK (
            parent_comment_id IS NULL
            OR parent_comment_id <> id
        ),

    CONSTRAINT chk_comment_text_state
        CHECK (
            (
                deleted_at IS NULL
                AND comment_text IS NOT NULL
                AND comment_text ~ '[^[:space:]]'
            )
            OR
            (
                deleted_at IS NOT NULL
                AND comment_text IS NULL
            )
        ),

    CONSTRAINT chk_comment_timestamps
        CHECK (
            deleted_at IS NULL
            OR deleted_at >= created_at
        )
);

COMMIT;
