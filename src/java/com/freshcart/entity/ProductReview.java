package com.freshcart.entity;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.Basic;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;
import javax.persistence.Temporal;
import javax.persistence.TemporalType;
import javax.validation.constraints.Size;
import javax.xml.bind.annotation.XmlRootElement;

@Entity
@Table(name = "PRODUCT_REVIEW")
@XmlRootElement
@NamedQueries({
    @NamedQuery(name = "ProductReview.findAll", query = "SELECT r FROM ProductReview r ORDER BY r.datePosted DESC"),
    @NamedQuery(name = "ProductReview.findById", query = "SELECT r FROM ProductReview r WHERE r.id = :id"),
    @NamedQuery(name = "ProductReview.findByProductId", query = "SELECT r FROM ProductReview r WHERE r.productId = :productId ORDER BY r.datePosted DESC"),
    @NamedQuery(name = "ProductReview.findByCustomerId", query = "SELECT r FROM ProductReview r WHERE r.customerId = :customerId ORDER BY r.datePosted DESC")
})
public class ProductReview implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Basic(optional = false)
    @Column(name = "ID")
    private Integer id;

    @Basic(optional = false)
    @Column(name = "PRODUCT_ID")
    private Integer productId;

    @Basic(optional = false)
    @Column(name = "CUSTOMER_ID")
    private Integer customerId;

    @Size(max = 100)
    @Column(name = "CUSTOMER_NAME")
    private String customerName;

    @Basic(optional = false)
    @Column(name = "RATING")
    private Integer rating;

    @Size(max = 1000)
    @Column(name = "COMMENTS")
    private String comments;

    @Column(name = "DATE_POSTED")
    @Temporal(TemporalType.TIMESTAMP)
    private Date datePosted;

    public ProductReview() {
    }

    public ProductReview(Integer id) {
        this.id = id;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public Integer getCustomerId() {
        return customerId;
    }

    public void setCustomerId(Integer customerId) {
        this.customerId = customerId;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public Integer getRating() {
        return rating != null ? rating : 5;
    }

    public void setRating(Integer rating) {
        this.rating = rating;
    }

    public String getComments() {
        return comments != null ? comments : "";
    }

    public void setComments(String comments) {
        this.comments = comments;
    }

    public Date getDatePosted() {
        return datePosted;
    }

    public void setDatePosted(Date datePosted) {
        this.datePosted = datePosted;
    }

    @Override
    public int hashCode() {
        int hash = 0;
        hash += (id != null ? id.hashCode() : 0);
        return hash;
    }

    @Override
    public boolean equals(Object object) {
        if (!(object instanceof ProductReview)) {
            return false;
        }
        ProductReview other = (ProductReview) object;
        if ((this.id == null && other.id != null) || (this.id != null && !this.id.equals(other.id))) {
            return false;
        }
        return true;
    }

    @Override
    public String toString() {
        return "com.freshcart.entity.ProductReview[ id=" + id + " ]";
    }
}
