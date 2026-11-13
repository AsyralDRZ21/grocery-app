package com.freshcart.entity;

import java.util.Date;
import javax.annotation.Generated;
import javax.persistence.metamodel.SingularAttribute;
import javax.persistence.metamodel.StaticMetamodel;

@Generated(value="EclipseLink-2.7.12.v20230209-rNA", date="2026-11-13T22:32:33")
@StaticMetamodel(ProductReview.class)
public class ProductReview_ { 

    public static volatile SingularAttribute<ProductReview, String> comments;
    public static volatile SingularAttribute<ProductReview, Integer> productId;
    public static volatile SingularAttribute<ProductReview, Integer> customerId;
    public static volatile SingularAttribute<ProductReview, Integer> rating;
    public static volatile SingularAttribute<ProductReview, Integer> id;
    public static volatile SingularAttribute<ProductReview, Date> datePosted;
    public static volatile SingularAttribute<ProductReview, String> customerName;

}